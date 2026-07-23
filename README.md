# JD Cookie Grabber

京东 App Cookie 自动抓取工具（iOS 越狱插件）

## 功能

- ✅ 自动捕获京东 App 的所有 Cookie（包括 `pt_key`、`pt_pin` 等关键字段）
- ✅ 支持京东主 App (com.360buy.jdmobile)
- ✅ 实时监控 Cookie 变化并自动保存
- ✅ 支持 NSHTTPCookieStorage、NSURLSession、WKWebView 多种抓取方式
- ✅ Cookie 保存到固定路径：`/var/mobile/Documents/jd_cookie.txt`

## 安装方法

### 方法一：GitHub Release 下载

1. 前往 [Releases](https://github.com/YOUR_USERNAME/JDCookieGrabber/releases) 下载最新的 `JDCookieGrabber.deb`

2. 传输到越狱设备：
   ```bash
   scp JDCookieGrabber.deb root@<设备IP>:/var/root/
   ```

3. SSH 连接设备并安装：
   ```bash
   ssh root@<设备IP>
   dpkg -i /var/root/JDCookieGrabber.deb
   killall -9 SpringBoard
   ```

### 方法二：直接从 GitHub Actions 下载

1. 前往 [Actions](https://github.com/YOUR_USERNAME/JDCookieGrabber/actions) 页面
2. 选择最新的成功构建
3. 下载 `JDCookieGrabber` artifact
4. 解压后按方法一的步骤 2-3 安装

## 使用方法

1. 安装插件后重启 SpringBoard
2. 打开京东 App 并登录
3. 正常使用 App（浏览商品、添加购物车等）
4. Cookie 会自动保存到 `/var/mobile/Documents/jd_cookie.txt`

### 查看 Cookie

```bash
ssh root@<设备IP>
cat /var/mobile/Documents/jd_cookie.txt
```

### 导出 Cookie 到电脑

```bash
scp root@<设备IP>:/var/mobile/Documents/jd_cookie.txt ./jd_cookie.txt
```

## 兼容性

- **iOS 版本**：14.0 - 17.x
- **越狱工具**：Dopamine、palera1n、Taurine、unc0ver、Odyssey 等
- **依赖**：MobileSubstrate / Cydia Substrate / libhooker
- **架构**：arm64（iPhone 5s 及以后）

## 技术原理

1. **NSHTTPCookieStorage Hook**：监控系统级别的 Cookie 存储变化
2. **NSURLSession Hook**：拦截网络请求头中的 Cookie
3. **WKWebView Hook**：捕获 WebView 中的 Cookie
4. **异步写入**：避免阻塞主线程，不影响 App 性能

## 输出格式

```
=== Captured at 2026-01-15 12:34:56 ===
pt_key=AAJkxxxxx-xxxxxxxxxxxx
pt_pin=jd_xxxxxxxx
pwdt_id=jd_xxxxxxxx
...

Cookie: pt_key=AAJkxxxxx-xxxxxxxxxxxx; pt_pin=jd_xxxxxxxx; ...
```

## 故障排查

### 插件未生效

```bash
# 检查插件是否安装
dpkg -l | grep jdcookie

# 查看系统日志
cat /var/log/syslog | grep JDCookieGrabber

# 重新注入
su mobile -c uicache
killall -9 SpringBoard
```

### Cookie 文件为空

1. 确认京东 App 已登录
2. 尝试在 App 内进行操作（浏览商品、搜索等）
3. 检查文件权限：`ls -la /var/mobile/Documents/jd_cookie.txt`

### 京东 App 闪退

可能触发了越狱检测，安装反越狱检测插件：

```bash
# Sileo/Cydia 搜索安装以下任一插件
- Shadow
- Liberty Lite
- A-Bypass
- Hestia
```

## 开发

### 本地编译

```bash
# 克隆仓库
git clone https://github.com/YOUR_USERNAME/JDCookieGrabber.git
cd JDCookieGrabber

# 配置 Theos
export THEOS=~/theos

# 编译
make package

# 安装到设备（需配置 SSH）
make package install THEOS_DEVICE_IP=<设备IP>
```

### 查看日志

```bash
# 实时查看 Tweak 日志
ssh root@<设备IP>
tail -f /var/log/syslog | grep JDCookieGrabber
```

## 免责声明

本工具仅供学习和个人自动化使用，请勿用于任何违法用途。使用本工具产生的任何后果由使用者自行承担。

## License

MIT License
