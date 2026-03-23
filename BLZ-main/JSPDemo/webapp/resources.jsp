<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String currentPage = "resources";
String pageTitle = "心晴疗愈 | 资源中心";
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
                        <div class="section-label">Resources & FAQ</div>
                        <h1>资源中心负责建立专业感，也负责告诉用户“下一步可以做什么”。</h1>
                        <p>很多成熟平台官网都会有文章、主题页、常见问题与危机说明。这里我们把这些模块整合为一页，方便后续继续扩展成内容栏目。</p>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="resource-grid">
                        <article class="info-card">
                            <span class="card-tag">主题 01</span>
                            <h3>压力与焦虑自助</h3>
                            <p>适合放入呼吸练习、地面化方法、情绪识别与日常节奏建议。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">主题 02</span>
                            <h3>睡眠与恢复</h3>
                            <p>适合逐步扩展睡前流程、放松音频、环境整理和作息稳定建议。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">主题 03</span>
                            <h3>书写与情绪表达</h3>
                            <p>适合引导式书写、感受命名和“我今天最需要什么”的提示卡。</p>
                        </article>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container faq-grid">
                    <article class="faq-card">
                        <div class="section-label">常见问题</div>
                        <h2>FAQ</h2>
                        <details open>
                            <summary>平台适合哪些用户？</summary>
                            <p>适合有压力管理、情绪波动、睡眠困扰、自我照顾需求的人群，尤其适合作为日常支持入口。</p>
                        </details>
                        <details>
                            <summary>它能替代心理咨询或精神科诊疗吗？</summary>
                            <p>不能。平台适合作为自助支持与陪伴工具，但不替代诊断、治疗与紧急干预。</p>
                        </details>
                        <details>
                            <summary>为什么要把资源中心做成官网的一部分？</summary>
                            <p>因为心理健康平台必须同时建立“可理解性”和“可信赖感”，资源内容与FAQ正是官网的重要信任模块。</p>
                        </details>
                    </article>

                    <article class="faq-card">
                        <div class="section-label">安全提醒</div>
                        <h2>危机支持说明</h2>
                        <p>如果你或身边的人正处于即时危险、自伤伤人风险或急性危机状态，请优先联系当地急救资源、医院或危机干预热线。</p>
                        <ul class="support-list">
                            <li>请根据所在地寻找当地紧急援助电话。</li>
                            <li>如你在美国，可拨打或短信联系 988 寻求危机支持。</li>
                            <li>平台更适合作为日常支持与陪伴，不适合在危机情境中单独依赖。</li>
                        </ul>
                    </article>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="cta-banner">
                        <div>
                            <h3>继续进入体验阶段</h3>
                            <p>资源中心回答“为什么可信”，工作台负责回答“今天我可以开始做什么”。</p>
                        </div>
                        <div class="section-actions">
                            <a class="link-btn link-primary" href="login.jsp">前往登录</a>
                            <a class="link-btn link-ghost" href="dashboard.jsp">查看工作台</a>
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
