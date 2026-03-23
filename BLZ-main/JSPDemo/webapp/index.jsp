<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
String currentPage = "home";
String pageTitle = "心晴疗愈 | 心理疗愈平台官网";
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
            <section class="hero-section">
                <div class="container hero-grid hero-grid-home">
                    <div class="hero-copy hero-copy-home">
                        <div class="eyebrow">Psychological Healing Platform</div>
                        <div class="hero-copy-compact">
                            <h1>给情绪一个被看见、被陪伴、被慢慢修复的地方。</h1>
                            <p>心晴疗愈面向个人、家庭与机构，提供情绪签到、呼吸放松、睡眠支持、自我记录与专业转介的连续陪伴体验。</p>
                            <div class="hero-highlights hero-highlights-home hero-highlights-compact">
                                <div class="pill">无需登录即可开始对话</div>
                                <div class="pill">官网展示与真实使用一体化</div>
                            </div>
                        </div>
                        <h1>给情绪一个被看见、被陪伴、被慢慢修复的地方。</h1>
                        <p>
                            心晴疗愈是一个面向个人、家庭与机构的心理疗愈平台原型，围绕情绪签到、呼吸放松、睡眠支持、自我记录、资源学习和专业转介来设计，
                            让官网既像市面上常见的平台首页，也能承接真实使用场景。
                        </p>
                        <div class="hero-actions hero-actions-home hero-actions-legacy">
                            <a class="link-btn link-ghost" href="programs.jsp">查看疗愈方案</a>
                        </div>
                        <div class="hero-highlights hero-highlights-home hero-highlights-legacy">
                            <div class="pill">多页面官网结构</div>
                            <div class="pill">登录后进入会员工作台</div>
                            <div class="pill">支持注册与持续陪伴</div>
                        </div>
                    </div>

                    <div class="hero-card hero-card-home">
                        <div class="grid-2 home-metric-grid">
                            <div class="metric-card warm">
                                <span>官网模块</span>
                                <strong>5 页</strong>
                                <p>首页、介绍、方案、资源、联系，符合常见平台官网结构。</p>
                            </div>
                            <div class="metric-card cool">
                                <span>核心功能</span>
                                <strong>6 项</strong>
                                <p>情绪签到、呼吸练习、睡眠支持、记录、计划、转介。</p>
                            </div>
                            <div class="metric-card purple">
                                <span>会员体验</span>
                                <strong>1 站式</strong>
                                <p>登录后进入交互式疗愈工作台，形成持续使用路径。</p>
                            </div>
                            <div class="panel-card">
                                <span class="card-tag">设计方向</span>
                                <h3>像官网，也像产品入口</h3>
                                <p>前台负责建立信任与解释产品，后台工作台负责真正承接用户每天的情绪管理动作。</p>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="container hero-center-cta">
                    <a class="link-btn link-spotlight link-spotlight-center" href="chat.jsp">立即体验陪伴</a>
                    <div class="hero-center-note">无需登录，点击后直接跳转到聊天页面。</div>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="section-head">
                        <div class="section-label">为什么这样设计</div>
                        <h2>我们先从心理支持的真实需求出发，再决定平台功能。</h2>
                        <p class="section-subtitle">
                            功能规划参考了公开的心理健康资料与市面常见心理平台模块：官网往往要同时回答“你是谁、能解决什么、怎么开始、可信不可信、在哪里深入体验”。
                        </p>
                    </div>

                    <div class="grid-3">
                        <article class="info-card">
                            <span class="card-tag">情绪识别</span>
                            <h3>情绪签到</h3>
                            <p>很多用户首先需要的不是复杂治疗流程，而是一个足够简单的入口：今天我感觉怎么样。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">即时调节</span>
                            <h3>呼吸与正念放松</h3>
                            <p>官网模块里通常会强调可以“立即开始”的工具，因此我们把呼吸练习放进平台核心能力。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">恢复支持</span>
                            <h3>睡眠与自我照顾</h3>
                            <p>睡眠、作息和压力恢复是心理疗愈平台常见场景，适合放在首页与方案页长期承接。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">表达容器</span>
                            <h3>书写记录</h3>
                            <p>用户往往需要一个可积累的自我记录空间，把“混乱的感受”转化成“可回看的线索”。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">平台信任</span>
                            <h3>资源中心与FAQ</h3>
                            <p>市面平台官网通常会有知识内容、常见问题和边界说明，用来建立安全感与专业感。</p>
                        </article>
                        <article class="info-card">
                            <span class="card-tag">升级路径</span>
                            <h3>专业支持转介</h3>
                            <p>心理疗愈类平台不能只做“自助”，还要明确何时建议求助专业人员，以及如何获得帮助。</p>
                        </article>
                    </div>
                </div>
            </section>

            <section class="section">
                <div class="container">
                    <div class="section-head">
                        <div class="section-label">站点结构</div>
                        <h2>按照常见平台官网模块，把访问路径分成“了解 → 信任 → 体验 → 留存”。</h2>
                    </div>

                    <div class="grid-2">
                        <article class="panel-card">
                            <span class="card-tag">了解</span>
                            <h3>首页 + 平台介绍</h3>
                            <p>先帮助用户快速知道平台定位、服务边界、疗愈理念以及适合的人群。</p>
                            <ul class="check-list">
                                <li>品牌主张与核心价值</li>
                                <li>产品能力概览</li>
                                <li>心理支持不是紧急医疗的说明</li>
                            </ul>
                        </article>

                        <article class="panel-card">
                            <span class="card-tag">信任</span>
                            <h3>疗愈方案 + 资源中心</h3>
                            <p>用功能模块、FAQ、内容主题和危机支持说明来建立专业感与可信度。</p>
                            <ul class="check-list">
                                <li>功能模块和服务流程</li>
                                <li>常见问题与使用边界</li>
                                <li>自助与专业支持的衔接</li>
                            </ul>
                        </article>

                        <article class="panel-card">
                            <span class="card-tag">体验</span>
                            <h3>登录 / 注册</h3>
                            <p>像成熟平台官网一样，访问者可以随时从导航进入会员体验区，开始个人化练习。</p>
                            <ul class="check-list">
                                <li>真实注册与登录</li>
                                <li>受保护的会员页面</li>
                                <li>登录后自动跳入工作台</li>
                            </ul>
                        </article>

                        <article class="panel-card">
                            <span class="card-tag">留存</span>
                            <h3>疗愈工作台</h3>
                            <p>工作台承接持续使用：每日签到、呼吸训练、疗愈记录和支持计划都能按账号保存浏览器端数据。</p>
                            <ul class="check-list">
                                <li>情绪签到</li>
                                <li>一分钟呼吸练习</li>
                                <li>记录与计划跟踪</li>
                            </ul>
                        </article>
                    </div>

                    <div class="cta-banner">
                        <div>
                            <h3>想先看看完整路线？</h3>
                            <p>你可以先浏览公开页面，再注册账号进入工作台，也可以直接用预置账号体验产品原型。</p>
                        </div>
                        <div class="section-actions">
                            <a class="link-btn link-secondary" href="register.jsp">注册账号</a>
                            <a class="link-btn link-ghost" href="resources.jsp">查看资源中心</a>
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
