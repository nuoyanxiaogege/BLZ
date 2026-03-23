<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String currentPage = "programs";
String pageTitle = "心晴疗愈 | 疗愈方案";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><%= pageTitle %></title>
    <link rel="stylesheet" href="assets/css/site.css">
</head>
<body>
    <div class="page-shell">
        <%@ include file="WEB-INF/jspf/public-nav.jspf" %>

        <main>
            <section class="page-hero">
                <div class="container">
                    <div class="page-hero-card">
                        <div class="section-label">Healing Programs</div>
                        <h1>把“心理支持”拆成用户真正愿意每天使用的 6 个模块。</h1>
                        <p>疗愈方案页对应市面平台里最常见的“功能/服务”板块：它负责把抽象理念变成具体能力，帮助访客知道登录之后到底能做什么。</p>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="grid-3">
                        <article class="info-card">
                            <span class="card-tag">01</span>
                            <h3>情绪签到</h3>
                            <p>用 5 个状态词帮助用户快速识别今天的感受，降低开始门槛。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">02</span>
                            <h3>呼吸练习</h3>
                            <p>用 1 分钟的引导式呼吸，把“平台价值”落到即时体验层。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">03</span>
                            <h3>睡眠支持</h3>
                            <p>在公开页与资源页持续输出睡前放松、作息修复和恢复建议。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">04</span>
                            <h3>疗愈记录</h3>
                            <p>写下今天最需要被照顾的一部分，让情绪从“模糊”变成“可表达”。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">05</span>
                            <h3>支持计划</h3>
                            <p>把疗愈变成可以被完成的小动作，而不是空泛的“我要好起来”。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">06</span>
                            <h3>专业转介</h3>
                            <p>在必要时提醒用户寻求专业支持，明确平台边界和升级路径。</p>
                        </article>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="grid-2">
                        <article class="panel-card">
                            <div class="section-label">典型路径</div>
                            <h2>一个常见用户会怎么使用它？</h2>
                            <ol class="timeline">
                                <li>
                                    <span class="timeline-badge">1</span>
                                    <div>
                                        <strong>先在官网了解平台</strong>
                                        <p>浏览首页、平台介绍与疗愈方案，确认这是不是适合自己的支持类型。</p>
                                    </div>
                                </li>
                                <li>
                                    <span class="timeline-badge">2</span>
                                    <div>
                                        <strong>注册并进入工作台</strong>
                                        <p>完成登录后，从情绪签到和一分钟呼吸练习开始建立最小使用动作。</p>
                                    </div>
                                </li>
                                <li>
                                    <span class="timeline-badge">3</span>
                                    <div>
                                        <strong>通过记录与计划形成留存</strong>
                                        <p>把疗愈记录和支持计划持续沉淀，形成“每天都能回来”的理由。</p>
                                    </div>
                                </li>
                            </ol>
                        </article>

                        <article class="panel-card">
                            <div class="section-label">登录后工作台</div>
                            <h2>会员工作台会承接哪些交互？</h2>
                            <ul class="check-list">
                                <li>每日情绪签到与情绪次数统计</li>
                                <li>1 分钟呼吸节奏练习</li>
                                <li>疗愈记录与本地保存</li>
                                <li>支持计划清单与完成计数</li>
                                <li>危机提醒和资源建议入口</li>
                            </ul>
                        </article>
                    </div>

                    <div class="cta-banner">
                        <div>
                            <h3>想直接体验这些功能？</h3>
                            <p>你可以先用预置账号登录，或者注册一个自己的账号后进入工作台。</p>
                        </div>
                        <div class="section-actions">
                            <a class="link-btn link-primary" href="login.jsp">立即登录</a>
                            <a class="link-btn link-ghost" href="register.jsp">创建账号</a>
                        </div>
                    </div>
                </div>
            </section>
        </main>

        <%@ include file="WEB-INF/jspf/public-footer.jspf" %>
    </div>
    <script src="assets/js/site.js"></script>
</body>
</html>
