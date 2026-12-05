# 把检查接进 Gradle（复制后改版本号）

> 版本号与 AGP / Kotlin 强相关，**必须与工程实际版本对齐**，不要直接抄。
> 这里只给"接法"，不给"版本承诺"。

## 1. 版本目录（`gradle/libs.versions.toml`）

```toml
[versions]
detekt = "1.23.8"          # 以官方最新为准
ktlintPlugin = "12.1.2"    # org.jlleitschuh.gradle.ktlint 插件版本

[plugins]
detekt = { id = "io.gitlab.arturbosch.detekt", version.ref = "detekt" }
ktlint = { id = "org.jlleitschuh.gradle.ktlint", version.ref = "ktlintPlugin" }
```

## 2. 根 `build.gradle.kts`

```kotlin
plugins {
    alias(libs.plugins.detekt) apply false
    alias(libs.plugins.ktlint) apply false
}
```

## 3. 模块 `build.gradle.kts`

```kotlin
plugins {
    alias(libs.plugins.detekt)
    alias(libs.plugins.ktlint)
}

android {
    lint {
        lintConfig = file("$rootDir/configs/lint.xml")
        abortOnError = true
        warningsAsErrors = false   // 先别开；噪声会让团队关掉整个 lint
    }
}

detekt {
    config.setFrom(files("$rootDir/configs/detekt.yml"))
    buildUponDefaultConfig = true   // 关键：未配置项用默认值
}

// 让 ./gradlew check 一次跑完：lint + ktlint + detekt + 单测
tasks.named("check") {
    dependsOn("ktlintCheck", "detekt")
}
```

## 4. 三条常用命令

```powershell
./gradlew lint                  # Android Lint（资源/API/权限/可访问性）
./gradlew ktlintFormat          # 自动修格式
./gradlew detekt                # 代码异味
```

## 5. 已知坑

| 坑 | 现象 | 处理 |
|---|---|---|
| `buildUponDefaultConfig` 没开 | 只跑配置文件里的几条，其余规则静默失效 | 一定要开 |
| ktlint 与 detekt 规则重叠 | 同一问题报两次，团队直接关掉 | 在 `ktlint.editorconfig` 里关掉重复项 |
| `maxIssues: 0` 一上来就红一片 | 新工程/老工程都跑不动 | 先设 20，每周收紧一次直到 0 |
| Compose 函数被 detekt 判过长 | 大量误报 | `LongMethod` 阈值或对 `@Composable` 加 `@Suppress` |
