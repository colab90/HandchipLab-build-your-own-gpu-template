# GitHub Actions CI

直接推送到 `main`，或合并 Pull Request 到 `main`，都会触发 **RTL CI**。任务在 `ubuntu:24.04` 容器中运行。

使用此模板创建仓库后，在新仓库的 **Settings → Secrets and variables → Actions → Variables** 中配置：

| 变量 | 用途 |
| --- | --- |
| `STUDENT_ID` | 学员编号，作为环境变量提供给 CI；不改变现有回调协议。 |
| `HANDCHIPLAB_CALLBACK_URL` | 接收 CI 状态的回调地址；不需要回调时留空。 |

启用回调时，还需在同页的 **Secrets** 中配置 `HANDCHIPLAB_CALLBACK_SECRET`，用于给回调请求签名。不要在由学员控制的仓库之间复用同一个签名密钥。

- 未设置回调且没有 `.handchiplab/lesson` 时，CI 只检查 RTL 能否编译。
- 课程仓库在 `.handchiplab/lesson` 中写入 `lesson-01` 或 `lesson-02` 后，CI 会运行对应的仿真测试。
- 回调地址和签名密钥必须同时配置，且启用回调时必须指定课程。
