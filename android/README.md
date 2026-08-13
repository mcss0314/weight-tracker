# 安卓封装（原生 WebView）

把 `weight-tracker/app.html` 封装成安卓 App。App 本身是原生壳：一个全屏 WebView 加载打包进 `assets/` 的 `app.html`，因此**完全离线可用**、数据自动存本机 `localStorage`；填了同步码后照常与你的 Node 后端双向同步。

## 云打包 APK（免装 Android Studio，手机用户推荐）

如果你只用手机、也不想在电脑装 Android Studio，用 GitHub 免费云端编译：

1. 注册 [GitHub](https://github.com) 账号（免费）。
2. 新建一个仓库（New repository），名字随意，选 Public。
3. 进入仓库 → **Add file → Upload files**，把 `weight-tracker/` 文件夹里的**内容**（`app.html`、`server/`、`test/`、`android/`、`README.md`、`.github/` 等）整个拖进去上传。
   - 注意：上传的是 `weight-tracker/` 文件夹的**里面**，不是套着一层 `weight-tracker/` 文件夹。
4. 提交后会自动触发构建（仓库 **Actions** 标签页能看到进度，约几分钟）。
5. 跑完后进入该次运行 → 底部 **Artifacts** → 下载 `weight-tracker-app-debug`，解压得到 `app-debug.apk`。
6. 把 APK 发到手机点击安装（允许「安装未知来源应用」）。

> 已内置 `.github/workflows/build-apk.yml`，无需你写任何东西；缺 `gradle-wrapper.jar` 也不影响（云端用 `gradle` 直接编译）。

## 目录结构

```
android/                         ← 用 Android Studio 打开这个文件夹
  settings.gradle
  build.gradle
  gradle.properties
  gradle/wrapper/gradle-wrapper.properties
  app/
    build.gradle                 ← 构建前会把 ../app.html 自动拷入 assets
    proguard-rules.pro
    src/main/
      AndroidManifest.xml
      assets/                    ← 由构建任务自动生成 app.html
      java/com/dawang/weighttracker/MainActivity.java
      res/                       ← 图标 / 主题 / 文案
```

## 构建 APK（Android Studio，推荐）

1. 安装 [Android Studio](https://developer.android.com/studio)（自带 JDK 17 与 Android SDK）。
2. 打开 **`weight-tracker/android/`** 这个文件夹（务必保持 `weight-tracker/` 目录完整，构建时会读取同级的 `../app.html`）。
3. 首次同步会自动下载 Gradle 8.7 与依赖；如提示缺少 `gradle-wrapper.jar`，见下方「关于 Gradle wrapper」。
4. 菜单 **Build → Build App Bundle(s) / APK(s) → Build APK(s)**，产物在 `app/build/outputs/apk/debug/app-debug.apk`。
5. 安装到手机：数据线 + `adb install app-debug.apk`，或直接把 APK 拷到手机点击安装（需允许「安装未知来源应用」）。

> 想改 App 名称 / 包名：App 名称在 `res/values/strings.xml` 的 `app_name`；包名在 `app/build.gradle` 的 `namespace` / `applicationId`（改完记得同步移动 `java/com/dawang/weighttracker/MainActivity.java` 目录，或改 `MainActivity` 的 `package` 声明）。

## 命令行构建（可选）

需自行安装 JDK 17、Android SDK，并把 SDK 路径写入 `android/local.properties`：

```
sdk.dir=C\:\\Users\\<你>\\AppData\\Local\\Android\\Sdk
```

然后：

```sh
cd android
gradlew assembleDebug        # Windows 下为 gradlew.bat
```

## 关于 Gradle wrapper

正常 Android Studio 项目会在 `gradle/wrapper/` 里带一个二进制 `gradle-wrapper.jar`，本仓库因无法在无网络环境生成该二进制而未附带。两种解决办法任选其一：

- **最简单**：用 Android Studio 的 **File → New → Project…** 新建一个任意空项目，然后把本目录里的 `settings.gradle`、`build.gradle`、`gradle.properties`、`app/` 覆盖进去（新项目会自带可用的 wrapper）；或
- 先在本机装任意版本 Gradle，然后在 `android/` 目录执行 `gradle wrapper --gradle-version 8.7`，它会生成 `gradle-wrapper.jar` 与 `gradlew(.bat)`。

## 已处理的 WebView 细节

| 需求 | 处理方式 |
|---|---|
| 离线数据 | `setDomStorageEnabled(true)`，`localStorage` 持久化 |
| 双向同步 | `setAllowUniversalAccessFromFileURLs(true)` + 后端 CORS `*`，`file://` 页可直接 `fetch` 你的服务器 |
| 导出 CSV/Excel/JSON | JS 桥 `window.Android.saveFile(name, base64, mime)`，写入系统「下载」目录（API 29+ 用 MediaStore，无需权限） |
| 导入 JSON | 实现 `onShowFileChooser`，点击导入弹出系统文件选择器 |
| `prompt()`（添加训练/习惯） | 实现 `onJsPrompt`，弹原生输入框 |
| `confirm()`（清空/重载/导入确认） | 实现 `onJsConfirm`，弹原生确认框 |
| 旋转屏幕 | `configChanges` 阻止重建，避免表单丢失 |
| http 局域网同步 | `usesCleartextTraffic=true`（生产建议 HTTPS） |

## 隐私 / 安全

- 与网页版一致：数据按 `SHA-256(同步码)` 分桶存于你的服务器，原始同步码不上传；数据本身明文，建议 HTTPS。
- 未做端到端加密；App 数据存于应用私有目录，卸载即清除，记得用「导出 JSON」做备份。

## 版本参数

- 包名 `com.dawang.weighttracker`，应用名「减脂健身追踪台」
- `minSdk 26`（Android 8.0+）、`targetSdk 34`、`compileSdk 34`
- AGP 8.5.2 / Gradle 8.7 / JDK 17
