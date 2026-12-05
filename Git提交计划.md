# Git 提交计划与执行记录

本项目由齐轶独立完成，采用主干开发：`master` 始终保持可构建、可运行，按“一个模块一次提交”拆分，提交信息使用 `feat|chore|test|docs(scope): 说明` 格式，便于在报告中按功能追溯。

## 一、提交拆分（10 次）

| 序号 | 提交信息 | 涉及文件 |
|---|---|---|
| 1 | `chore: 初始化 AccountBook 工程骨架` | 工程配置、AppScope、EntryAbility、资源文件 |
| 2 | `feat(model): 新增记账记录实体与收支类型枚举` | `entry/src/main/ets/model/Record.ets`、`RecordRouteParams.ets` |
| 3 | `feat(common): 新增日期工具与金额校验` | `entry/src/main/ets/common/DateUtil.ets` |
| 4 | `feat(storage): 基于 Preferences 实现记录持久化` | `service/PrefsRecordStorage.ets` |
| 5 | `feat(repository): 实现增删改查、筛选与月度统计` | `service/RecordRepository.ets` |
| 6 | `feat(summary): 收支汇总、结余与 Canvas 分类饼图` | `pages/Summary.ets` |
| 7 | `feat(add): 记一笔、编辑回填与删除二次确认` | `pages/AddRecord.ets` |
| 8 | `feat(list): 全部记录、收支筛选与月份切换` | `pages/RecordList.ets` |
| 9 | `test: 补充 16 条仓库与金额校验单元测试` | `entry/src/test/` |
| 10 | `docs: 补充 README、运行截图与操作录屏` | `README.md`、`docs/` |

## 二、执行与检查

```bash
# 逐模块提交
git add entry/src/main/ets/model
git commit -m "feat(model): 新增记账记录实体与收支类型枚举"
# …… 依次完成表内第 2—10 条

# 提交前检查
git status
git log --oneline --graph
git log --pretty=format:"%h %s"   # 导出短哈希，回填报告表 4.1
```

- `.gitignore` 已排除 `build`、`oh_modules`、`.hvigor`、`.idea`、`entry/.test`。
- 仓库为 **Public**，保证教师可直接访问。
- 报告表 4.1 的短哈希与 `git log` 输出一致；学习通答案处的仓库链接与账号名与本仓库一致。
