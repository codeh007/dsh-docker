# dsh-docker

用 Docker Compose 运行单用户 [DeepSeek Harness Web](https://github.com/deepseek-ai/deepseek-harness)。这是非官方打包，直接运行官方 `dsh web`。宿主机不需要安装 Node、pnpm 或 DSH。

## 本机使用

使用支持 Linux 容器的 Docker 和 Compose v2.24.4 或更新版本。在本仓库根目录运行：

```sh
docker compose up -d --build
docker compose logs -f dsh
```

打开日志中**最新**的 `http://127.0.0.1:3081/?token=…`，在「设置 → 模型」配置模型，新会话选择 `/workspace`。按 Ctrl+C 只退出日志。登录链接是凭据，不要转发或贴进 issue。需要换端口时，在本目录的 `.env` 中设置 `DSH_PORT=3082`，再运行上面的命令。

`docker compose down` 会移除容器，重新 `up` 会复用同一项目的两个卷：`state` 保存配置、凭据、插件与会话，`workspace` 保存源码和构建产物。升级前停机备份两个卷。**`down -v` 会删除两个卷，包括尚未推送的代码。** 不同实例请使用不同的 Compose 项目名和本机端口。

## 开发插件

用 `docker compose exec dsh bash` 进入容器。在 `/workspace` 下克隆插件仓库，按插件说明安装依赖并构建，再用 `dsh plugin --profile web add ./path/to/plugin` 安装本地目录或打好的 `.tgz`。路径相对容器当前目录，目录安装后不要移动源码。退出容器终端，运行 `docker compose restart dsh`，再从最新日志登录。更新本地插件时，重新构建并重启服务。

只安装可信插件。插件和 DSH 以同一用户运行，可访问该实例的文件和凭据。Agent 的受限 Shell 依赖主机内核与容器策略允许的 [Bubblewrap 或 Landlock](https://github.com/deepseek-ai/deepseek-harness/blob/e018ed8b99eca2bef24dcd5299146e4e9ab002c4/packages/sandbox/sandbox-local/README.zh.md#L73-L81)。旧内核可能只支持部分限制，两者均不可用时受限命令会失败。不要为此授予容器特权或挂载 Docker socket。

## 已有 Docker 反向代理或 Tunnel

此模式不发布宿主端口。以下以 Linux 为例，将下列变量放在本目录的 `.env` 中，把示例域名换成实际域名（不含协议和路径）：

```dotenv
COMPOSE_PROJECT_NAME=web_demo
COMPOSE_FILE=compose.yaml:compose.proxy.yaml
DSH_HOST=dsh.example.org
```

首次运行 `docker network create web_demo-proxy` 创建专用网络，名称为 `<项目名>-proxy`。让代理容器也接入该网络，例如 `docker network connect web_demo-proxy my-proxy`，将 `my-proxy` 换成实际容器名。若代理由另一个 Compose 项目管理，在其配置里声明同一外部网络，避免代理重建后丢失连接。不要把 DSH 加入数据库所在的网络。

用与本机模式相同的 `up` 和 `logs` 命令启动。代理回源 `http://dsh:3080`，对外提供 HTTPS，保留原始 Host、转发 WebSocket 升级，并按[官方代理要求](https://github.com/deepseek-ai/deepseek-harness/blob/e018ed8b99eca2bef24dcd5299146e4e9ab002c4/docs/user/guide/public-deployments.zh.md#L15-L27)处理会话 Cookie。域名和 TLS 由代理配置，DSH 仍要求登录。
