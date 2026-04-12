targetScope = 'resourceGroup'

@description('Deployment location for all resources.')
param location string = resourceGroup().location

@description('Virtual machine name.')
param vmName string = 'vm-runner-01'

@description('Admin username for the Linux VM.')
param adminUsername string = 'azureuser'

@description('SSH public key content for the admin user.')
param adminPublicKey string

@description('VM size.')
param vmSize string = 'Standard_B2s'

@description('VNet name.')
param vnetName string = 'vm-runner-vnet'

@description('Subnet name.')
param subnetName string = 'default'

@description('Address prefix for the VNet.')
param vnetAddressPrefix string = '10.20.0.0/16'

@description('Address prefix for the subnet.')
param subnetAddressPrefix string = '10.20.1.0/24'

@description('NSG name.')
param nsgName string = 'vm-runner-nsg'

@description('Allow SSH only from this source prefix. Replace with your office/global IP range.')
param adminSourcePrefix string = '203.0.113.10/32'

@description('Create and attach a Public IP to the VM NIC when true.')
param enablePublicIp bool = true

@description('Public IP resource name when enabled.')
param publicIpName string = 'vm-runner-pip'

@description('Enable Custom Script Extension when true.')
param enableCustomScriptExtension bool = false

@description('Script URLs downloaded by Custom Script Extension.')
param customScriptFileUris array = []

@description('Command executed by Custom Script Extension.')
param customScriptCommandToExecute string = 'echo "Custom Script Extension executed."'

var nicName = '${vmName}-nic'

var ipConfigurationBase = {
  name: 'ipconfig1'
  properties: {
    privateIPAllocationMethod: 'Dynamic'
    subnet: {
      id: subnet.id
    }
  }
}

resource nsg 'Microsoft.Network/networkSecurityGroups@2023-09-01' = {
  name: nsgName
  location: location
  properties: {
    securityRules: [
      {
        name: 'Allow-SSH-From-Trusted-Source'
        properties: {
          protocol: 'Tcp'
          sourcePortRange: '*'
          destinationPortRange: '22'
          sourceAddressPrefix: adminSourcePrefix
          destinationAddressPrefix: '*'
          access: 'Allow'
          priority: 1000
          direction: 'Inbound'
        }
      }
    ]
  }
}

resource vnet 'Microsoft.Network/virtualNetworks@2023-09-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: {
      addressPrefixes: [
        vnetAddressPrefix
      ]
    }
    subnets: [
      {
        name: subnetName
        properties: {
          addressPrefix: subnetAddressPrefix
          networkSecurityGroup: {
            id: nsg.id
          }
        }
      }
    ]
  }
}

resource subnet 'Microsoft.Network/virtualNetworks/subnets@2023-09-01' existing = {
  parent: vnet
  name: subnetName
}

resource publicIp 'Microsoft.Network/publicIPAddresses@2023-09-01' = if (enablePublicIp) {
  name: publicIpName
  location: location
  sku: {
    name: 'Standard'
  }
  properties: {
    publicIPAllocationMethod: 'Static'
  }
}

resource nic 'Microsoft.Network/networkInterfaces@2023-09-01' = {
  name: nicName
  location: location
  properties: {
    ipConfigurations: [
      enablePublicIp
        ? union(ipConfigurationBase, {
            properties: {
              publicIPAddress: {
                id: publicIp.id
              }
            }
          })
        : ipConfigurationBase
    ]
  }
}

resource vm 'Microsoft.Compute/virtualMachines@2023-09-01' = {
  name: vmName
  location: location
  properties: {
    hardwareProfile: {
      vmSize: vmSize
    }
    osProfile: {
      computerName: vmName
      adminUsername: adminUsername
      linuxConfiguration: {
        disablePasswordAuthentication: true
        ssh: {
          publicKeys: [
            {
              path: '/home/${adminUsername}/.ssh/authorized_keys'
              keyData: adminPublicKey
            }
          ]
        }
      }
    }
    storageProfile: {
      imageReference: {
        publisher: 'Canonical'
        offer: '0001-com-ubuntu-server-jammy'
        sku: '22_04-lts-gen2'
        version: 'latest'
      }
      osDisk: {
        createOption: 'FromImage'
        managedDisk: {
          storageAccountType: 'Premium_LRS'
        }
      }
    }
    networkProfile: {
      networkInterfaces: [
        {
          id: nic.id
          properties: {
            primary: true
          }
        }
      ]
    }
  }
}

resource vmCustomScript 'Microsoft.Compute/virtualMachines/extensions@2023-09-01' = if (enableCustomScriptExtension) {
  parent: vm
  name: 'customScript'
  location: location
  properties: {
    publisher: 'Microsoft.Azure.Extensions'
    type: 'CustomScript'
    typeHandlerVersion: '2.1'
    autoUpgradeMinorVersion: true
    settings: {
      fileUris: customScriptFileUris
      commandToExecute: customScriptCommandToExecute
    }
  }
}

output vmId string = vm.id
output vmPrivateIp string = nic.properties.ipConfigurations[0].properties.privateIPAddress
output publicIpAddress string = enablePublicIp
  ? publicIp!.properties.ipAddress
  : ''
