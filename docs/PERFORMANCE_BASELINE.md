# 大型世界性能基线

更新时间：2026-07-25

本基线对应详细实施计划中的最低容量验收：500 个实体、10,000 个事件和 20 个派生分支仍可搜索、打开并继续推演。可重复脚本位于 `benchmark/large_world_benchmark_test.dart`，不随常规单元测试自动运行。

## 基线环境

- Windows 11 专业版 64 位，版本 10.0.26200
- Intel Core i9-14900KF，24 核 / 32 逻辑处理器
- 63.8 GB 内存
- E 盘 NTFS
- Flutter 3.44.8、Dart 3.12.2
- Drift `NativeDatabase.memory()`，单进程测试模式

内存数据库用于稳定比较应用层写入、检查点压缩、事件重放与查询开销，不代表手机闪存或桌面磁盘的端到端延迟。原生真机基线仍需在 Beta 打包阶段补充。

## 2026-07-25 结果

| 场景 | 结果 | 验收门槛 |
| --- | ---: | ---: |
| 写入 500 个带搜索索引的实体 | 165 ms | 30,000 ms |
| 批量追加 10,000 个事件并生成 40 个检查点 | 20,352 ms | 120,000 ms |
| 打开 10,000 条主分支历史 | 63 ms | 10,000 ms |
| 搜索指定中文实体与事件 | 132 ms | 5,000 ms |
| 创建 20 个分支并逐个切回主线 | 48,617 ms | 120,000 ms |
| 切换到末个分支并继续追加事件 | 1,128 ms | 10,000 ms |

最终数据规模为 500 个实体、10,000 个主线事件、21 个总分支（主线加 20 个派生分支）和 40 个自动检查点，所有断言通过。

## 运行方式

在仓库根目录运行：

```powershell
$env:TEMP = 'E:\CodexData\world-weaver\temp\active'
$env:TMP = $env:TEMP
$env:PUB_CACHE = 'E:\CodexData\world-weaver\cache\pub'
E:\CodexData\world-weaver\toolchains\flutter-3.44.8\bin\flutter.bat test --no-pub benchmark\large_world_benchmark_test.dart -r expanded
```

测试会输出一行以 `WORLD_WEAVER_BENCHMARK` 开头的 JSON，便于后续版本或设备采集与比较。任一核心操作超过当前宽松回归门槛时，测试失败。
