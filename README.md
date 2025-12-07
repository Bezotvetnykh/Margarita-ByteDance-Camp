# iOS 待办任务应用

这是我在 2025 字节跳动客户端工程训练营（TikTok iOS）中的作业项目。

## 功能概述

- 使用 SwiftUI 编写的 iOS 待办任务管理应用；
- 支持添加 / 编辑 / 删除任务：
  - 标题（title）
  - 截止时间（deadline）
  - 优先级：高 / 中 / 低
  - 分类：工作 / 生活 / 学习
- 列表按截止时间升序排序；
- 高优先级任务使用红色标识；
- 已完成任务标题划横线显示；
- 支持筛选：
  - 全部 / 已完成 / 未完成
  - 按分类：工作 / 生活 / 学习；
- 使用 UserDefaults 本地持久化存储任务数据；
- 使用 `UNUserNotificationCenter` 实现本地通知：
  - 任务截止时间前 30 分钟提醒；
  - 启动时自动申请通知权限。

## 技术栈

- Swift 5
- SwiftUI
- Combine
- UserNotifications
- UserDefaults（本地数据存储）

如果有任何问题，欢迎在训练营群里交流 🙌
