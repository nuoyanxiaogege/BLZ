<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
request.setCharacterEncoding("UTF-8");

if (!Boolean.TRUE.equals(session.getAttribute("loggedIn"))) {
    response.sendRedirect("login.jsp");
    return;
}

String username = String.valueOf(session.getAttribute("username"));
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>心晴疗愈 | 会员工作台</title>
    <link rel="stylesheet" href="assets/css/site.css">
</head>
<body class="workspace-page" data-username="<%= username %>">
    <div class="workspace-shell">
        <section class="workspace-hero">
            <div class="workspace-topbar">
                <div>
                    <div class="eyebrow">Healing Workspace</div>
                    <h1>欢迎回来，<%= username %></h1>
                    <p>这里是你的个人疗愈工作台：今天的情绪、呼吸练习、疗愈记录和支持计划，都可以在这里被温柔地安放下来。</p>
                </div>
                <div class="section-actions">
                    <a class="link-btn link-ghost" href="index.jsp">返回官网</a>
                    <a class="link-btn link-ghost" href="resources.jsp">资源中心</a>
                    <a class="link-btn link-primary" href="logout.jsp">退出登录</a>
                </div>
            </div>

            <div class="workspace-stats">
                <div class="metric-card warm">
                    <span>已完成计划</span>
                    <strong data-completed-count>0</strong>
                    <p>帮助你把恢复变成可完成的小动作。</p>
                </div>
                <div class="metric-card cool">
                    <span>情绪签到次数</span>
                    <strong data-mood-count>0</strong>
                    <p>不是为了打卡，而是为了更了解自己。</p>
                </div>
                <div class="metric-card purple">
                    <span>疗愈记录状态</span>
                    <strong data-journal-state>尚未保存记录</strong>
                    <p>一段文字，也可以成为照顾自己的开始。</p>
                </div>
            </div>
        </section>

        <main class="workspace-main">
            <div class="workspace-grid">
                <section class="workspace-card">
                    <header>
                        <div>
                            <div class="section-label">AI Chat</div>
                            <h3>开启新对话</h3>
                        </div>
                    </header>
                    <p>进入独立聊天页面，和接入的大模型进行连续对话，并随时查看或清除历史记录。</p>
                    <div class="resource-list">
                        <a class="resource-chip" href="chat.jsp">
                            <span>进入聊天页面</span>
                            <span class="soft-label">开始新的 AI 对话</span>
                        </a>
                    </div>
                </section>

                <section class="workspace-card">
                    <header>
                        <div>
                            <div class="section-label">Step 01</div>
                            <h3>今日情绪签到</h3>
                        </div>
                    </header>
                    <p data-mood-status>今天还没有签到，先选一个最接近你状态的词。</p>
                    <div class="mood-grid">
                        <button class="mood-btn" type="button" data-mood="calm" data-label="平静">平静</button>
                        <button class="mood-btn" type="button" data-mood="tired" data-label="疲惫">疲惫</button>
                        <button class="mood-btn" type="button" data-mood="anxious" data-label="焦虑">焦虑</button>
                        <button class="mood-btn" type="button" data-mood="low" data-label="低落">低落</button>
                        <button class="mood-btn" type="button" data-mood="hopeful" data-label="希望">希望</button>
                    </div>
                </section>

                <section class="workspace-card">
                    <header>
                        <div>
                            <div class="section-label">Step 02</div>
                            <h3>一分钟呼吸练习</h3>
                        </div>
                    </header>
                    <div class="breathing-box">
                        <div class="breathing-ring" data-breathing-time>60</div>
                        <div>
                            <p data-breathing-hint>吸气 4 秒、停留 2 秒、呼气 4 秒，跟着节奏慢下来。</p>
                            <button class="btn btn-primary" type="button" data-breathing-start>开始练习</button>
                        </div>
                    </div>
                </section>

                <section class="workspace-card">
                    <header>
                        <div>
                            <div class="section-label">Step 03</div>
                            <h3>疗愈记录</h3>
                        </div>
                    </header>
                    <label class="field">
                        <span>今天最需要被照顾的一件事</span>
                        <textarea data-journal-input placeholder="例如：我今天很累，但我愿意先让自己休息 15 分钟。"></textarea>
                    </label>
                    <div class="journal-meta">
                        <span data-journal-time>还没有保存记录</span>
                        <button class="btn btn-secondary" type="button" data-journal-save>保存记录</button>
                    </div>
                </section>

                <section class="workspace-card">
                    <header>
                        <div>
                            <div class="section-label">Step 04</div>
                            <h3>今日支持计划</h3>
                        </div>
                    </header>
                    <div class="plan-input-row">
                        <input type="text" data-plan-input placeholder="添加一个今天能做到的小计划">
                        <button class="btn btn-primary" type="button" data-plan-add>添加</button>
                    </div>
                    <ul class="plan-list" data-plan-list></ul>
                </section>

                <section class="workspace-card">
                    <header>
                        <div>
                            <div class="section-label">支持提示</div>
                            <h3>给自己的提醒</h3>
                        </div>
                    </header>
                    <div class="support-note">
                        心理疗愈更像“节奏调整”和“持续照顾”，不是一次性完成任务。你不需要一次做很多，只需要今天愿意开始一点点。
                    </div>
                </section>

                <section class="workspace-card">
                    <header>
                        <div>
                            <div class="section-label">快速入口</div>
                            <h3>继续浏览公开模块</h3>
                        </div>
                    </header>
                    <div class="resource-list">
                        <a class="resource-chip" href="programs.jsp">
                            <span>查看疗愈方案</span>
                            <span class="soft-label">功能模块说明</span>
                        </a>
                        <a class="resource-chip" href="resources.jsp">
                            <span>查看资源中心</span>
                            <span class="soft-label">FAQ 与危机支持</span>
                        </a>
                        <a class="resource-chip" href="contact.jsp">
                            <span>联系我们</span>
                            <span class="soft-label">演示留言入口</span>
                        </a>
                    </div>
                </section>
            </div>
        </main>
    </div>

    <script src="assets/js/dashboard.js"></script>
</body>
</html>
