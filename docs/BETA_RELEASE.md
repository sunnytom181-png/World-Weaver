# Beta 发布清单

本文只描述可复现且不会泄露凭据的 Beta 构建路径。仓库不保存上传证书、密码、Apple 团队凭据或已签名安装包。

## 当前产物边界

手动触发 GitHub Actions 的 `Beta artifacts` 工作流后：

- Android 作业在 `beta` environment 中读取上传证书和四个 secret，输出经过真实上传证书签名的 APK 与 AAB。
- iOS 作业只做 `--no-codesign` 编译检查。`Runner.app` 不能安装、不能提交 TestFlight，也不算 iOS Beta。
- macOS 和 Windows 作业输出未签名应用，适合内部冒烟测试；对外分发前仍需平台签名、安装器/商店打包和原生验收。
- 所有作业先通过格式、静态分析和完整测试门禁。产物保留 7～14 天，不提交到 Git。

## Android 签名

正式发布构建不再回退到 Flutter 模板的调试证书。缺少或只提供部分签名参数时，Gradle 会明确失败。

本机构建：

1. 创建只用于上传的 keystore，并妥善离线备份。
2. 将 `android/key.properties.example` 复制为被 Git 忽略的 `android/key.properties`。
3. 修改四个值后运行：

   ```bash
   flutter build apk --release --build-name=1.0.0 --build-number=1
   flutter build appbundle --release --build-name=1.0.0 --build-number=1
   ```

GitHub Actions 的 `beta` environment 需要以下 secret：

- `ANDROID_KEYSTORE_BASE64`：完整 keystore 文件的 Base64 文本。
- `ANDROID_STORE_PASSWORD`
- `ANDROID_KEY_ALIAS`
- `ANDROID_KEY_PASSWORD`

建议给 `beta` environment 配置 required reviewer。工作流只把 keystore 解码到临时 runner，不写入仓库或构建产物。

## Apple 平台

TestFlight 产物必须在有完整 Xcode、Apple Developer 团队、分发证书和 provisioning profile 的受信任 macOS 环境中生成。当前仓库没有这些外部凭据，因此不会把无签名编译结果冒充 TestFlight 包。

准备好团队凭据后：

1. 在 Xcode 中确认 Bundle ID、Team、Signing & Capabilities 和唯一 build number。
2. 运行 `flutter build ipa --build-name=<版本> --build-number=<递增编号>`。
3. 在 Xcode Organizer 验证并上传，或使用组织批准的 App Store Connect 上传方式。
4. 在 TestFlight 真机完成启动、导入导出、模型凭据、暂停/恢复和无障碍验收。

macOS 对外分发还需要 Developer ID/App Store 签名、公证或商店归档；CI 的未签名 `.app` 只用于编译与内部测试。

## Windows

CI 输出的是完整 Release 目录，不是 Microsoft Store 包，也没有代码签名。对外 Beta 前仍需：

1. 选择 MSIX/安装器或 Microsoft Store 分发路径。
2. 配置发布者身份和代码签名证书。
3. 在干净的 Windows 机器安装并运行 Windows App Certification Kit。
4. 验证数据库迁移、文件选择器、安全存储、附件另存为和 `.worldsim` 往返。

## 发布前门禁

- `dart format --output=none --set-exit-if-changed lib test`
- `flutter analyze`
- `flutter test`
- 对候选安装包执行 `docs/ACCESSIBILITY_QA.md` 的人工检查，保存真实设备截图和读屏结果。
- 使用 `docs/PERFORMANCE_BASELINE.md` 的阈值复核大世界基线。
- 在全新用户目录完成新建世界、推演、分支比较、带附件加密导出、重复导入与错误密码测试。
- 确认导出包、日志、Actions 产物和仓库历史不包含 API key、私有请求头、keystore 或密码。
- 记录版本、build number、commit SHA、平台、签名身份、测试设备和已知问题。

只有 Android 签名作业成功并在真机验收后，APK/AAB 才可称为 Android Beta。只有经过 Apple 分发签名并上传成功的 IPA 才可称为 TestFlight Beta。
