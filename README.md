# 个人记账本 AccountBook

《移动应用开发基础》期末大作业。基于 HarmonyOS（ArkTS + ArkUI）实现的单机记账应用，支持收支录入、金额校验、分类统计饼图、按月筛选与本地持久化。

- 姓名：齐轶
- 学号：20240313130
- 班级：24物联1
- 专业：物联网工程（华为班）
- 指导教师：王旗
- GitHub 账号：qy20240313130
- 仓库地址：https://github.com/qy20240313130/qy20240313130

![运行效果](docs/figs/fig_ui_real.png)

> 下方“运行展示”含三个页面截图、数据恢复对比和 29 秒操作录屏。

## 一、功能清单

| 编号 | 功能 | 说明 |
|---|---|---|
| F1 | 收支录入 | 金额、类型（收入/支出）、分类、日期、备注五个字段；日期默认当天 |
| F2 | 金额校验 | 非空、纯数字、大于 0、最多两位小数、单笔不超过 100 万，不通过弹窗提示 |
| F3 | 记录列表 | 按 id 展示全部记录，收入绿色、支出红色，显示日期与备注 |
| F4 | 条件筛选 | 全部 / 收入 / 支出三档切换，叠加月份筛选 |
| F5 | 修改与删除 | 点击列表项进入编辑；删除前二次确认，编辑页也可删除 |
| F6 | 月度汇总 | 本月收入、本月支出、本月结余，切换月份后同步刷新 |
| F7 | 分类饼图 | Canvas 绘制环形饼图，按分类支出金额降序排列并显示占比 |
| F8 | 本地持久化 | Preferences 整表存储，重启应用后数据完整恢复 |
| F9 | 空状态 | 无记录时列表与饼图给出引导文案 |
| F10 | 异常降级 | 本地 JSON 损坏时降级为空列表，保证应用可以正常启动 |

## 二、技术栈

- 开发工具：DevEco Studio 5.0.13 Release
- SDK：HarmonyOS SDK 5.0.5（API 17），Stage 模型；`compatibleSdkVersion` 为 5.0.0(12)
- 运行环境：HarmonyOS 模拟器 HarmonyOS 5.0.5(17)，1260×2720
- 语言与框架：ArkTS、ArkUI（声明式 UI）、@ohos/hypium 单元测试
- 数据持久化：@kit.ArkData 的 Preferences（`account_book_store` / `records_json`）
- 关键组件：List / ListItem、TextInput、Canvas、DatePickerDialog、AlertDialog、ForEach、@Builder、@Prop
- 页面导航：@kit.ArkUI 的 router

## 三、目录结构

```
AccountBook
├─ AppScope/                            应用级配置与图标
├─ entry/src/main/ets/
│  ├─ entryability/EntryAbility.ets      应用入口，加载 pages/Summary
│  ├─ model/
│  │  ├─ Record.ets                      记账记录实体、类型枚举、分类常量、JSON 序列化
│  │  └─ RecordRouteParams.ets           页面跳转参数（id=-1 新增，>0 修改）
│  ├─ common/DateUtil.ets                日期格式化、今天、月份键、金额校验
│  ├─ service/
│  │  ├─ RecordRepository.ets            业务仓库：增删改查、筛选、月度统计（含 RecordStorage 接口）
│  │  └─ PrefsRecordStorage.ets          Preferences 存储实现
│  └─ pages/
│     ├─ Summary.ets                     收支汇总、结余、Canvas 饼图
│     ├─ AddRecord.ets                   记一笔 / 编辑 / 删除
│     └─ RecordList.ets                  全部记录、筛选、月份切换
├─ entry/src/test/
│  ├─ List.test.ets                      测试入口
│  └─ RecordRepository.test.ets          16 条单元测试（含 FakeStorage 打桩）
└─ docs/
   ├─ screenshots/                       真实模拟器截图
   ├─ figs/                              报告用架构图、流程图、界面图、恢复验证图
   ├─ demo.mp4                           29 秒操作录屏
   ├─ make_report_figs.py                截图拼接脚本
   ├─ gen_figs.py                        架构图/流程图生成脚本
   └─ 运行与录屏说明.md                   真机、模拟器运行与截图/录屏步骤
```

## 四、运行步骤

1. 用 DevEco Studio 打开 `AccountBook` 目录（File → Open），等待 Sync 完成。
2. 选择 Phone 模拟器或真机（API 12 及以上）。使用模拟器时，在 Device Manager 中启动 `Huawei_Phone`。
3. 点击 Run；若使用真机，先在 File → Project Structure → Signing Configs 勾选自动签名并登录华为账号。
4. 应用启动后进入「收支汇总」页，点「记一笔」录入第一笔记录。
5. 需要命令行构建时，在项目根目录执行：

```bash
hvigorw assembleHap --mode module -p product=default -p buildMode=debug
```

```bash
hvigorw test --mode module -p module=entry@default -p buildMode=debug
```

> 本地 SDK 版本不是 API 17 时，把 `build-profile.json5` 中的 `compatibleSdkVersion` 改为本机已安装版本即可，源码无需改动。

## 五、单元测试

- 位置：`entry/src/test/RecordRepository.test.ets`
- 运行方式：在 DevEco Studio 中右键该文件 → Run，或在终端执行 `hvigorw test --mode module -p module=entry@default -p buildMode=debug`
- 设计：`FakeStorage` 实现 `RecordStorage` 接口，用内存字符串模拟磁盘，业务代码不依赖真机存储
- 覆盖：正常 9 条、边界 3 条、异常 4 条，共 16 条，对应报告表 5.1
- 结果：`Tests run: 16, Failure: 0, Error: 0, Pass: 16, Ignore: 0`

## 六、Git 提交记录

个人独立完成，提交信息遵循 `feat|fix|test|docs(scope): 说明` 格式，按模块拆分，保证每次提交只做一件事。完整短哈希见报告表 4.1。

## 七、运行展示

### 7.1 三个主要页面（模拟器真实截图）

<p>
<img src="docs/screenshots/01-summary.png" width="31%" alt="收支汇总页" />
<img src="docs/screenshots/02-add.png" width="31%" alt="记一笔页" />
<img src="docs/screenshots/03-list.png" width="31%" alt="全部记录页" />
</p>

三页拼接图（报告图 6.1）：`docs/figs/fig_ui_real.png`

### 7.2 操作录屏（29 秒）

[![点击查看完整录屏](docs/demo-preview.gif)](docs/demo.mp4)

点击上图可打开完整 MP4：`docs/demo.mp4`。录屏覆盖：汇总页 → 全部记录（支出/收入筛选）→ 记一笔 18.00 元 → 保存后汇总刷新 → 强制结束进程并重启恢复。

### 7.3 数据恢复与异常提示

<p>
<img src="docs/screenshots/04-restore-a.png" width="31%" alt="重启前" />
<img src="docs/screenshots/04-restore-b.png" width="31%" alt="重启后" />
<img src="docs/screenshots/05-error.png" width="31%" alt="金额校验提示" />
</p>

重启前后收入 3000.00、支出 225.50、结余 2774.50 与四类占比完全一致（报告图 6.2）。另见编辑页 `docs/screenshots/06-edit.png`。

### 7.4 文件索引

| 文件 | 内容 |
|---|---|
| `docs/screenshots/01-summary.png` | 收支汇总页（含 Canvas 分类饼图） |
| `docs/screenshots/02-add.png` | 记一笔页（金额、分类、日期、备注已填写） |
| `docs/screenshots/03-list.png` | 全部记录页（收入/支出筛选与备注） |
| `docs/screenshots/04-restore-a.png`、`04-restore-b.png` | 强制结束进程前后的数据对比 |
| `docs/screenshots/05-error.png` | 非法金额弹窗（金额为空） |
| `docs/screenshots/06-edit.png` | 编辑记录页（回填与删除入口） |
| `docs/figs/fig_ui_real.png` | 三页运行截图拼接图（报告图 6.1） |
| `docs/figs/fig_restore_real.png` | 数据恢复对比图（报告图 6.2） |
| `docs/demo.mp4` | 29 秒操作录屏 |
| `docs/demo-preview.gif` | 14 秒录屏预览（README 内联播放） |

录屏步骤见 `docs/运行与录屏说明.md`。

## 八、已知限制

1. 数据整表读写，记录量很大时性能会下降，后续可换关系型数据库。
2. 未接入系统通知，暂无到期或超支提醒。
3. 仅适配手机竖屏，平板与折叠屏布局待补充。
4. 金额上限固定为 100 万，暂不支持多币种。
