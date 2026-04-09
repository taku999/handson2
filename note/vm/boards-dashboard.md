# VM Delivery Dashboard 設定記録

## 1. ダッシュボード概要
- Name: VM Delivery Dashboard
- Team: AZ400-handson2 Team
- Iteration: AZ400-handson2\\Sprint 1
- Purpose: VM の親 User Story と子 Task 進捗の可視化

## 2. 追加したウィジェット
### 2.1 Sprint Burndown
- Team: AZ400-handson2 Team
- Iteration: Sprint 1

### 2.2 Velocity
- Team: AZ400-handson2 Team
- Iteration range: 過去 3 Sprint

### 2.3 Work Item Chart
- Query: Shared Queries/VM Stories
- Chart type: Stacked bar
- Y-axis: State
- Aggregation: Count

### 2.4 Query Tile
- Query: Shared Queries/VM Open Tasks
- Display: 件数表示

## 3. クエリ定義
### 3.1 VM Stories
- Work Item Type = User Story
- Area Path Under AZ400-handson2

### 3.2 VM Tasks
- Work Item Type = Task
- Area Path Under AZ400-handson2

### 3.3 VM Open Tasks
- Work Item Type = Task
- State <> Closed
- Area Path Under AZ400-handson2

## 4. 権限
- Members: View 許可
- Project Administrators: Edit 許可

## 5. 確認結果
- ダッシュボード上で User Story の State 別件数可視化を確認
- Open Tasks 件数タイルが更新されることを確認
- Burndown と Velocity が表示されることを確認

![alt text](image.png)