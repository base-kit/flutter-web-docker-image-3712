# Flutter Web 3.7.12 开发环境镜像

用于 **Flutter Web 3.7.12 日常开发** 的 Docker 基础镜像，不是生产环境的 Web 服务器镜像。

- Docker Hub：`leiyi/flutter-web-3.7.12`
- Flutter：`3.7.12` stable（Dart `2.19.6`）
- 基础系统：Ubuntu 22.04
- 默认平台：`linux/amd64`
- 默认用户：`developer`（UID/GID `1000`）
- 默认命令：`flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080`

## 为什么只有 amd64

Flutter 3.7.12 官方 Linux SDK 的发布包是 x64 架构，官方没有提供对应的 Linux arm64 SDK。因此这个开发镜像只构建 `linux/amd64`，不在 arm64 上伪装一个不可用的原生镜像。

Apple Silicon（M 系列）可以直接用 Docker 的 amd64 模拟运行，功能完整，但构建/热重载速度会慢于原生 arm64：

```bash
docker run --rm -it \
  --platform linux/amd64 \
  -p 8080:8080 \
  -v "$PWD":/home/developer/app \
  leiyi/flutter-web-3.7.12:latest
```

## 镜像特性

- 直接从官方 `flutter_linux_3.7.12-stable.tar.xz` 安装，并校验官方 SHA-256
- 预启用 Web 支持，预缓存 Web 产物，容器第一次启动不需要重新下载 Flutter Web SDK
- 使用 `web-server` 设备，不依赖容器内的 Chrome
- 非 root 运行，`PUB_CACHE` 已固定到 `/home/developer/.pub-cache`
- 使用 `--no-install-recommends` 并清理 apt 缓存，减小镜像体积
- GitHub Actions 自动构建并推送到 Docker Hub；支持 GitHub Actions 构建缓存

## 使用方式

假设当前目录就是一个 Flutter Web 项目（包含 `pubspec.yaml`）：

```bash
docker run --rm -it \
  -p 8080:8080 \
  -v "$PWD":/home/developer/app \
  leiyi/flutter-web-3.7.12:latest
```

打开 `http://localhost:8080`。

如果只想进入 shell：

```bash
docker run --rm -it \
  -v "$PWD":/home/developer/app \
  --entrypoint bash \
  leiyi/flutter-web-3.7.12:latest
```

然后在容器内执行：

```bash
flutter pub get
flutter analyze
flutter test
flutter build web
```

如果宿主机用户 UID 不是 `1000`（常见于 Linux），可以覆盖用户，并把可写缓存放到 `/tmp`：

```bash
docker run --rm -it \
  --user "$(id -u):$(id -g)" \
  -e HOME=/tmp \
  -e PUB_CACHE=/tmp/.pub-cache \
  -p 8080:8080 \
  -v "$PWD":/home/developer/app \
  leiyi/flutter-web-3.7.12:latest
```

## 本地构建

```bash
docker build --platform linux/amd64 -t leiyi/flutter-web-3.7.12:local .
```

## 自动发布

推送到 `main` 或手动触发 `Build and publish Flutter Web dev image` 工作流后，会构建并推送：

- `latest`（默认分支）
- `3.7.12`
- `sha-<commit>`

需要在仓库的 **Settings → Secrets and variables → Actions** 中配置：

| Name | Value |
| --- | --- |
| `DOCKERHUB_TOKEN` | Docker Hub Access Token，需有 `leiyi/flutter-web-3.7.12` 的推送权限 |

Docker Hub 用户名在 workflow 中固定为 `leiyi`。

## 文件说明

- `Dockerfile`：Flutter 3.7.12 Web 开发基础镜像
- `.github/workflows/docker.yml`：构建并推送 Docker Hub
- `.dockerignore`：构建上下文忽略项
