# Tactical RMM

**English** | [简体中文](#简体中文)

![CI Tests](https://github.com/misakano7545/tacticalrmm/actions/workflows/ci-tests.yml/badge.svg?branch=develop)
[![codecov](https://codecov.io/gh/amidaware/tacticalrmm/branch/develop/graph/badge.svg?token=8ACUPVPTH6)](https://codecov.io/gh/amidaware/tacticalrmm)
[![Code style: black](https://img.shields.io/badge/code%20style-black-000000.svg)](https://github.com/python/black)

Tactical RMM is a remote monitoring & management tool, built with Django and Vue.\
It uses an [agent](https://github.com/misakano7545/rmmagent) written in golang and integrates with [MeshCentral](https://github.com/Ylianst/MeshCentral)

# [LIVE DEMO](https://demo.tacticalrmm.com/)

Demo database resets every hour. A lot of features are disabled for obvious reasons due to the nature of this app.

### [Discord Chat](https://discord.gg/upGTkWp)

### [Documentation](https://docs.tacticalrmm.com)

## Features

- Teamviewer-like remote desktop control
- Real-time remote shell
- Remote file browser (download and upload files)
- Windows Registry Editor
- Remote command and script execution (batch, powershell, python, nushell and deno scripts)
- Event log viewer
- Services management
- Windows patch management
- Automated checks with email/SMS/Webhook alerting (cpu, disk, memory, services, scripts, event logs)
- Automated task runner (run scripts on a schedule)
- Remote software installation via chocolatey
- Software and hardware inventory

## Windows agent versions supported

- Windows 7, 8.1, 10, 11,
- Server 2008R2, 2012R2, 2016, 2019, 2022, 2025

## Linux agent versions supported

- Any distro with systemd which includes but is not limited to: Debian (10, 11), Ubuntu x86_64 (18.04, 20.04, 22.04), Synology 7, centos, freepbx and more!

## Mac agent versions supported

- 64 bit Intel and Apple Silicon (M-Series)

## Sponsorship Features

- Mac and Linux Agents
- Windows [Code Signed](https://docs.tacticalrmm.com/code_signing/) Agents
- Fully Customizable [Reporting](https://docs.tacticalrmm.com/ee/reporting/reporting_overview/) Module
- [Single Sign-On](https://docs.tacticalrmm.com/ee/sso/sso/) (SSO)

## Repository layout

This fork is a monorepo — the server, web UI, agent and everything they download live here:

| Path | What |
|---|---|
| `api/`, `natsapi/`, `docker/`, `ansible/`, `windows/`, `install.sh` … | RMM server |
| `web/` | Vue web UI (`tacticalrmm-web`) |
| `rmmagent/` | Go agent (`rmmagent`) |
| `meshctrl/` | Python meshctrl library |
| `taskmaster/`, `trmm-shared/` | Go modules used by the agent and nats-api |
| `community-scripts/` | built-in script library |
| `reporting-templates/` | shared report templates |

Tags: `v2026.M.D.HHMM` (Shanghai time) builds and releases the web tarball; `agent-v<ver>`
builds and releases the Windows agent installers.

## Installation / Backup / Restore / Usage

### Refer to the [documentation](https://docs.tacticalrmm.com)

This fork installs the same way; `install.sh`, `update.sh` and `restore.sh` already point at
`misakano7545/tacticalrmm` (branch `develop`) and pull the web UI from
`misakano7545/tacticalrmm-web` releases:

```bash
wget https://raw.githubusercontent.com/misakano7545/tacticalrmm/develop/install.sh
chmod +x install.sh && ./install.sh
```

The web UI release is tagged with Shanghai time, `v2026.M.D.HHMM` (month/day/hour unpadded,
minute two digits). Set `WEB_VERSION` in `api/tacticalrmm/tacticalrmm/settings.py` to the same
number without the `v` before tagging — `get_webtar_url` and the frontend image build both build
the release URL from it:

```bash
VERSION=$(TZ=Asia/Shanghai date +%Y.%-m.%-d.%-H%M)
[ "$(TZ=UTC date +%H)" = "$(TZ=Asia/Shanghai date +%H)" ] && VERSION=$(date -u -d '+8 hours' +%Y.%-m.%-d.%-H%M)
git tag "v$VERSION" && git push origin "v$VERSION"   # in tacticalrmm-web
```

## Languages / 多语言

The web UI and the backend alert text support English (`en-US`) and Simplified Chinese (`zh-CN` / `zh-hans`).

- **Web UI**: pick the language from the translate button in the toolbar or on the login page. The choice is stored in the browser's `localStorage` under `locale`. Strings are translated with [vue-i18n](https://vue-i18n.intlify.dev/) in the [tacticalrmm-web](https://github.com/misakano7545/tacticalrmm-web) repo; English source strings are the keys, `src/i18n/locales/zh-CN.json` holds the Chinese ones, so an untranslated string simply falls back to English.
- **Backend**: Django i18n is enabled (`USE_I18N`, `LANGUAGES`, `LocaleMiddleware`). The language is picked per request from `?lang=`, the session, then `Accept-Language`. Alert emails/SMS and API messages are wrapped in `gettext`; translations live in `api/tacticalrmm/locale/zh_Hans/LC_MESSAGES/django.po`, compiled to `django.mo`.

---

# 简体中文

[English](#tactical-rmm) | **简体中文**

Tactical RMM 是一个基于 Django 和 Vue 开发的远程监控与管理（RMM）工具。\
它使用 golang 编写的[代理程序](https://github.com/misakano7545/rmmagent)，并集成 [MeshCentral](https://github.com/Ylianst/MeshCentral)。

# [在线演示](https://demo.tacticalrmm.com/)

演示数据库每小时重置一次。出于安全考虑，演示环境中禁用了大量功能。

### [Discord 交流群](https://discord.gg/upGTkWp)

### [官方文档](https://docs.tacticalrmm.com)

## 功能

- 类似 Teamviewer 的远程桌面控制
- 实时远程命令行（Shell）
- 远程文件浏览器（上传与下载文件）
- Windows 注册表编辑器
- 远程命令与脚本执行（batch、powershell、python、nushell、deno 脚本）
- 事件日志查看器
- 服务管理
- Windows 补丁管理
- 自动检查与邮件/SMS/Webhook 告警（CPU、磁盘、内存、服务、脚本、事件日志）
- 自动任务执行（按计划运行脚本）
- 通过 chocolatey 远程安装软件
- 软硬件资产清单

## 支持的 Windows 代理版本

- Windows 7、8.1、10、11
- Server 2008R2、2012R2、2016、2019、2022、2025

## 支持的 Linux 代理版本

- 任何使用 systemd 的发行版，包括但不限于：Debian（10、11）、Ubuntu x86_64（18.04、20.04、22.04）、Synology 7、centos、freepbx 等

## 支持的 Mac 代理版本

- 64 位 Intel 与 Apple Silicon（M 系列）

## 赞助功能

- Mac 与 Linux 代理
- Windows [代码签名](https://docs.tacticalrmm.com/code_signing/)代理
- 完全可定制的[报表](https://docs.tacticalrmm.com/ee/reporting/reporting_overview/)模块
- [单点登录](https://docs.tacticalrmm.com/ee/sso/sso/)（SSO）

## 仓库结构

本 fork 是单仓库：服务端、Web 界面、代理以及它们下载的内容都在这里：

| 路径 | 内容 |
|---|---|
| `api/`、`natsapi/`、`docker/`、`ansible/`、`windows/`、`install.sh` … | RMM 服务端 |
| `web/` | Vue Web 界面（tacticalrmm-web） |
| `rmmagent/` | Go 代理（rmmagent） |
| `meshctrl/` | Python meshctrl 库 |
| `taskmaster/`、`trmm-shared/` | 代理与 nats-api 共用的 Go 模块 |
| `community-scripts/` | 内置脚本库 |
| `reporting-templates/` | 共享报表模板 |

标签：`v2026.M.D.HHMM`（上海时间）构建并发布前端 tar；`agent-v<ver>` 构建并发布 Windows 代理安装器。

## 安装 / 备份 / 还原 / 使用

### 请参阅[官方文档](https://docs.tacticalrmm.com)

本 fork 安装步骤相同，`install.sh` / `update.sh` / `restore.sh` 已经指向 `misakano7545/tacticalrmm`（`develop` 分支），前端 tar 取自 `misakano7545/tacticalrmm-web` 的 Release：

```bash
wget https://raw.githubusercontent.com/misakano7545/tacticalrmm/develop/install.sh
chmod +x install.sh && ./install.sh
```

前端版本号用上海时间 `v2026.M.D.HHMM`（月、日、时不补零，分两位）。打 tag 前把 `api/tacticalrmm/tacticalrmm/settings.py` 的 `WEB_VERSION` 改成同一个号（不带 `v`），`get_webtar_url` 和 frontend 镜像都按它拼 Release 地址：

```bash
VERSION=$(TZ=Asia/Shanghai date +%Y.%-m.%-d.%-H%M)
[ "$(TZ=UTC date +%H)" = "$(TZ=Asia/Shanghai date +%H)" ] && VERSION=$(date -u -d '+8 hours' +%Y.%-m.%-d.%-H%M)
git tag "v$VERSION" && git push origin "v$VERSION"   # 在 tacticalrmm-web 仓库
```

## 多语言

Web 界面与后端告警文案支持英文（`en-US`）和简体中文（`zh-CN` / `zh-hans`）。

- **Web 界面**：在工具栏或登录页的翻译按钮中选择语言，选择结果保存在浏览器的 `localStorage`（键名 `locale`）。文案翻译在 [tacticalrmm-web](https://github.com/misakano7545/tacticalrmm-web) 仓库中用 [vue-i18n](https://vue-i18n.intlify.dev/) 实现：英文原文即 key，中文词条在 `src/i18n/locales/zh-CN.json`，未翻译的条目自动回退为英文。
- **后端**：已启用 Django i18n（`USE_I18N`、`LANGUAGES`、`LocaleMiddleware`），语言按请求依次取 `?lang=`、session、`Accept-Language`。告警邮件/短信与 API 提示文案使用 `gettext` 包裹，翻译文件位于 `api/tacticalrmm/locale/zh_Hans/LC_MESSAGES/django.po`，编译产物为同目录下的 `django.mo`。
