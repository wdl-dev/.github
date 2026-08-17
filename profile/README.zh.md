# WDL

> English version: [README.md](README.md)

WDL 是一套开源基础设施，用于在你自己运维的服务器上运行 Workers 形态的应用。

WDL 是基于原版（stock）Cloudflare workerd 的自托管多租户 Workers 平台。它保留 Workers 编程模型和 Wrangler 式工作流，并在 workerd 之外补齐平台层：租户路由、控制 API、认证、KV、R2、D1、Durable Objects、Queues、Cron、Workflows、namespace-scoped AI、静态资源、bindings、secrets、日志、指标，以及部署生命周期工具。

该平台面向单区域生产运行，而不只是一个演示用的技术栈。D1 和 Durable Objects 具备明确的 failover 语义，runtime、scheduler 和 Workflows 的 dispatch 路径按多副本安全设计。平台运维方仍需负责容量规划、Redis/Valkey 与存储的持久性、入口防护，以及区域级灾备。

有两件事不要混为一谈：**软件本身**和**托管预览**。WDL 软件面向生产环境的自托管，部署在你自己的基础设施上；而 WDL Team 自己运营的那套实例（control plane 在 `api.wdl.dev`、worker 在 `*.wdl.sh`，以及跑在上面的 wdl.dev、wdl.md、chat.wdl.dev）会一直作为 demo 存在：它会随平台迭代随时滚动更新，可能不稳定，不提供任何可用性或持久性承诺——但它展示的就是 WDL 的真实能力。本组织无意运营一个对外提供承诺服务的公共 FaaS，在相当长的时间内也不会——这条赛道已经足够拥挤，我们专注在 self-hosted 基础设施上。

## 仓库

| 仓库 | 内容 |
| --- | --- |
| [`wdl-dev/wdl`](https://github.com/wdl-dev/wdl) | WDL 平台的 runtime 和 control plane。架构、HA/failover、运维、兼容性、安全模型和部署路径从这里开始。 |
| [`wdl-dev/cli`](https://github.com/wdl-dev/cli) | 租户 CLI，以 [`@wdl-dev/cli`](https://www.npmjs.com/package/@wdl-dev/cli) 发布。用于初始化项目、通过 Wrangler dry-run 在本地打包、部署不可变的 worker 版本、管理资源，以及 tail 日志。 |
| [`wdl-dev/site`](https://github.com/wdl-dev/site) | 公开站点 [wdl.dev](https://wdl.dev/)。它本身是一个第一方 WDL Worker，通过与普通租户应用相同的 CLI 路径部署。 |
| [`wdl-dev/docs`](https://github.com/wdl-dev/docs) | 文档站 [wdl.md](https://wdl.md/)。把这里各个仓库的 markdown 汇总到一个域名下，同样是一个第一方 WDL Worker。任何页面加 `.md` 后缀，或请求 `text/markdown`，agent 拿到的是源文本而不是页面。 |
| [`wdl-dev/chat`](https://github.com/wdl-dev/chat) | [chat.wdl.dev](https://chat.wdl.dev/)，一个用于构建 WDL Workers 的参考 demo，本身也是 WDL Worker：包含 AI agent、MicroVM 沙箱、临时 namespace 部署和 preview URL。 |
| [`wdl-dev/aws-sigv4`](https://github.com/wdl-dev/aws-sigv4) | 面向 web 标准运行时和 S3 兼容对象存储的小型零依赖 AWS SigV4 签名库，以 [`@wdl-dev/aws-sigv4`](https://www.npmjs.com/package/@wdl-dev/aws-sigv4) 发布。 |

这个组织也托管第一方应用。公开站点、文档站和 WDL Chat 都是部署到 WDL 上的普通 Workers：用 WDL 把第一方应用部署到 WDL 上。

## 从哪里开始

应用开发者用 `wdl` 把 Workers 形态的项目部署到平台运维方运行的 WDL 平台上。CLI 不会把代码发送到 Cloudflare；`wdl deploy` 只用 Wrangler 做本地打包。

平台运维方在自己的基础设施上运行 WDL。建议先读平台的[架构](https://github.com/wdl-dev/wdl/blob/main/docs/architecture.zh.md)、[安全模型](https://github.com/wdl-dev/wdl/blob/main/docs/security.zh.md)和[兼容性矩阵](https://github.com/wdl-dev/wdl/blob/main/docs/compatibility.zh.md)。

WDL 开发者的工作横跨平台、CLI、支持包、文档、示例和第一方 Workers。第一方应用应当通过与普通租户负载相同的 CLI 和 control plane 部署。

## Dogfooding

WDL 靠在其上运行真实应用来驱动开发。公开站点就是一个第一方 Worker，运行在 WDL 团队的托管预览（hosted preview）上。WDL Chat 是更大的参考 demo：一个运行在 WDL 上的 AI 辅助 Worker 开发应用，能生成 WDL Worker 代码、部署到临时 namespace，并调用 preview URL。

## Cloudflare

WDL 围绕原版 workerd 构建，而不是 fork 它。WDL 与 Cloudflare, Inc. 不存在隶属、认可或赞助关系；Cloudflare、Cloudflare Workers、Wrangler 和 workerd 是 Cloudflare, Inc. 的商标或注册商标。

## 链接

文档随各自的仓库分发，并汇总在 [wdl.md](https://wdl.md/)。Docker 镜像发布为 [`getwdl/wdl-workerd`](https://hub.docker.com/r/getwdl/wdl-workerd) 和 [`getwdl/wdl-rust`](https://hub.docker.com/r/getwdl/wdl-rust)，npm 包发布在 [`@wdl-dev`](https://www.npmjs.com/org/wdl-dev) 组织下。联系方式：<hi@wdl.dev>。

## 参与贡献

欢迎贡献。具体约定随各仓库维护，从你想参与的那个仓库的 README 开始。除非你明确声明其他条款，否则你有意提交以供收录的 contribution（定义见 Apache-2.0 license）均以 Apache-2.0 授权，不附加额外条款或条件。

## 许可证

除非另有说明，本组织中的 WDL 项目均以 Apache License 2.0 发布。
