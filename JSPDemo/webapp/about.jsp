<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String currentPage = "about";
String pageTitle = "心晴疗愈 | 平台介绍";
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
                        <div class="section-label">About The Platform</div>
                        <h1>我们把“心理疗愈平台”理解为：可解释、可开始、可坚持、可升级的支持系统。</h1>
                        <p>
                            与单纯的内容站不同，心晴疗愈既要承担官网展示功能，也要承担产品入口功能。
                            因此我们在平台介绍页里明确讲清楚：平台能做什么、不能做什么、为什么这样设计、适合哪些人使用。
                        </p>
                        <div class="badge-row">
                            <div class="mini-pill">面向长期压力与情绪波动</div>
                            <div class="mini-pill">强调循序渐进的自助练习</div>
                            <div class="mini-pill">保留专业支持转介路径</div>
                        </div>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="grid-3">
                        <article class="info-card">
                            <span class="card-tag">理念一</span>
                            <h3>先稳定，再深入</h3>
                            <p>平台优先提供可立即开始的支持：签到、呼吸、记录、睡眠准备，而不是让用户一上来面对复杂流程。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">理念二</span>
                            <h3>先陪伴，再转介</h3>
                            <p>很多人需要的是被持续陪伴与理解；当问题超出平台边界时，再清晰引导走向专业帮助。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">理念三</span>
                            <h3>先建立信任，再鼓励使用</h3>
                            <p>这也是为什么官网模块里必须有介绍、FAQ、资源中心和服务边界说明，而不只是一个登录按钮。</p>
                        </article>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="details-grid">
                        <article class="panel-card">
                            <div class="section-label">功能规划依据</div>
                            <h2>平台功能围绕常见心理健康支持要素搭建。</h2>
                            <ul class="check-list">
                                <li>压力管理：先让用户识别当前状态，再进入具体的自助练习。</li>
                                <li>睡眠支持：把作息、放松和恢复感作为长期陪伴模块。</li>
                                <li>自我表达：书写、记录和回顾有助于把情绪经验具体化。</li>
                                <li>社会支持与求助：平台需要告诉用户何时应进一步寻求专业帮助。</li>
                            </ul>
                        </article>

                        <article class="panel-card">
                            <div class="section-label">服务边界</div>
                            <h2>这是一个心理支持平台，不是紧急医疗替代品。</h2>
                            <ul class="check-list">
                                <li>适合：日常压力管理、情绪波动陪伴、自助练习入口。</li>
                                <li>不适合：在危机状态下替代线下急救、专业诊断或紧急干预。</li>
                                <li>如出现强烈风险，请尽快联系当地急救资源、医院或当地心理危机支持服务。</li>
                            </ul>
                        </article>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="cta-banner">
                        <div>
                            <h3>继续看下去</h3>
                            <p>如果你想进一步看功能是如何落到页面上的，可以继续进入疗愈方案页或直接进入会员工作台。</p>
                        </div>
                        <div class="section-actions">
                            <a class="link-btn link-primary" href="programs.jsp">查看疗愈方案</a>
                            <a class="link-btn link-ghost" href="login.jsp">进入会员工作台</a>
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
