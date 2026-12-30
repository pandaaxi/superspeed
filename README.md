## Superspeed.sh<sup>[1](#脚注1)</sup>

使用全国各地三大运营商和教育网<sup>[2](#脚注2)</sup>的测速节点进行全面测速<sup>[3](#脚注3)</sup>。

### 使用方法

```bash
bash <(curl -Lso- https://raw.githubusercontent.com/pandaaxi/superspeed/master/superspeed.sh)
```

### 说明

- 每次运行时自动获取最新的节点列表<sup>[4](#脚注4)</sup>，获取失败时使用脚本内置的备份列表。
- 自动跳过无法连接的节点。不同地区、不同网络可以连接的节点不同，部分运营商可能没有可用节点。
- 除在线列表外，还包括几所高校公开的 LibreSpeed 测速站，可在菜单中选择教育网节点单独测试。
- 北京、上海、广东的三网节点来自 [TcpQuality](https://github.com/ibsgss/TcpQuality)<sup>[5](#脚注5)</sup>，这些节点只测试下载，上传显示为 `-`。
- 测速使用 IPv4，暂不支持仅有 IPv6 的服务器。
- 只需要 `curl`，不再需要安装 Python、wget 和 Speedtest 命令行程序。
- 每个节点上传和下载各测试约 10 秒，网速较快时每个节点可能消耗 1 GB 以上的流量，请注意流量限制。

### 更新时间

节点更新时间：每次运行时自动获取

脚本更新时间：2026年12月30日

---

<a name="脚注1">1</a>: Modified from Oldking's script。

<a name="脚注2">2</a>: 四网测速包括中国大陆地区电信、联通、移动和教育网节点，详细测速中还包括广电等节点。

<a name="脚注3">3</a>: 使用 `curl` 通过 8 个并发连接直接测试各节点，结果可能与 Speedtest 客户端不同。

<a name="脚注4">4</a>: 节点列表来自 [spiritLHLS/speedtest.cn-CN-ID](https://github.com/spiritLHLS/speedtest.cn-CN-ID)。

<a name="脚注5">5</a>: 实际连接的是火山引擎对象存储（TOS）测速文件在各运营商的接入地址，由 TcpQuality 项目维护，可能随时失效。
