<%
String workspaceUsername = (String) request.getAttribute("workspaceUsername");
%>
<div class="workspace-shell psych-test-shell">
    <section class="workspace-hero psych-test-hero">
        <div class="workspace-topbar">
            <div>
                <div class="eyebrow">SDS Self-Rating Depression Scale</div>
                <h1>&#24515;&#29702;&#27979;&#35797;</h1>
                <p><%= workspaceUsername %>&#65292;&#35831;&#25353;&#26368;&#36817;&#19968;&#21608;&#30340;&#24863;&#21463;&#23436;&#25104; 20 &#36947;&#39064;&#12290;</p>
            </div>
            <div class="section-actions">
                <a class="link-btn link-ghost" href="dashboard.jsp">&#36820;&#22238;&#24037;&#20316;&#21488;</a>
                <a class="link-btn link-ghost" href="resources.jsp">&#25903;&#25345;&#36164;&#28304;</a>
                <button class="link-btn link-secondary" type="button" data-psych-reset>&#37325;&#26032;&#24320;&#22987;</button>
            </div>
        </div>

        <div class="workspace-stats psych-hero-stats">
            <div class="metric-card warm">
                <span>&#27979;&#35797;&#24418;&#24335;</span>
                <strong>SDS</strong>
                <p>&#25233;&#37057;&#33258;&#35780;&#37327;&#34920;&#39118;&#26684;&#39064;&#30446;&#65292;4 &#32423;&#39057;&#29575;&#35780;&#20998;&#12290;</p>
            </div>
            <div class="metric-card cool">
                <span>&#39064;&#30446;&#25968;&#37327;</span>
                <strong>20 &#39064;</strong>
                <p>&#24314;&#35758;&#36830;&#32493;&#23436;&#25104;&#65292;&#26356;&#23481;&#26131;&#24471;&#21040;&#31283;&#23450;&#32467;&#26524;&#12290;</p>
            </div>
            <div class="metric-card purple">
                <span>&#39044;&#35745;&#26102;&#38271;</span>
                <strong>&#32422; 5 &#20998;&#38047;</strong>
                <p>&#25353;&#29031;&#26368;&#36817;&#19968;&#21608;&#29366;&#24577;&#20316;&#31572;&#65292;&#19981;&#24517;&#36861;&#27714;&#8220;&#26631;&#20934;&#31572;&#26696;&#8221;&#12290;</p>
            </div>
        </div>
    </section>

    <main class="workspace-main">
        <div class="workspace-grid psych-layout">
            <aside class="psych-progress-dock" aria-label="&#31572;&#39064;&#36827;&#24230;&#38754;&#26495;">
                <section class="workspace-card psych-progress-card">
                    <header>
                        <div>
                            <div class="section-label">&#31572;&#39064;&#36827;&#24230;</div>
                            <h3>&#24403;&#21069;&#36827;&#23637;</h3>
                        </div>
                    </header>
                    <div class="psych-progress-meta">
                        <strong data-psych-progress-label>&#31532; 1 / 20 &#39064;</strong>
                        <span data-psych-progress-count>0 / 20 &#24050;&#20316;&#31572;</span>
                    </div>
                    <div class="psych-progress-track" aria-hidden="true">
                        <span class="psych-progress-fill" data-psych-progress-fill></span>
                    </div>
                    <div class="psych-nav-grid" data-psych-nav-grid></div>
                </section>
            </aside>

            <section class="workspace-card psych-question-card">
                <header>
                    <div>
                        <div class="section-label" data-psych-question-number>&#31532; 1 &#39064;</div>
                        <h3 data-psych-question-text>&#25105;&#35273;&#24471;&#38391;&#38391;&#19981;&#20048;&#65292;&#24773;&#32490;&#20302;&#27785;&#12290;</h3>
                    </div>
                </header>
                <div class="psych-option-list" data-psych-option-list></div>
                <div class="psych-question-actions">
                    <button class="btn btn-ghost" type="button" data-psych-prev>&#19978;&#19968;&#39064;</button>
                    <button class="btn btn-primary" type="button" data-psych-next>&#19979;&#19968;&#39064;</button>
                </div>
            </section>

            <section class="workspace-card workspace-card-wide psych-result-card" data-psych-result-card hidden>
                <header>
                    <div>
                        <div class="section-label">&#27979;&#35780;&#32467;&#26524;</div>
                        <h3>&#26368;&#36817;&#19968;&#27425;&#23436;&#25104;&#32467;&#26524;</h3>
                    </div>
                    <span class="soft-label" data-psych-result-time>&#23578;&#26410;&#29983;&#25104;&#32467;&#26524;</span>
                </header>
                <div class="psych-result-grid">
                    <div class="psych-result-score" data-psych-result-score>--</div>
                    <div class="psych-result-content">
                        <div class="psych-level-badge" data-psych-result-level>&#31561;&#24453;&#23436;&#25104;</div>
                        <p class="psych-result-summary" data-psych-result-summary>&#23436;&#25104;&#20840;&#37096; 20 &#36947;&#39064;&#21518;&#65292;&#23558;&#22312;&#36825;&#37324;&#29983;&#25104;&#26412;&#27425;&#27979;&#35780;&#30340;&#32467;&#26524;&#35828;&#26126;&#12290;</p>
                    </div>
                </div>
            </section>
        </div>
    </main>
</div>
