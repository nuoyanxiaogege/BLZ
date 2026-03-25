<%
String workspaceUsername = (String) request.getAttribute("workspaceUsername");
%>
<div class="workspace-shell psych-test-shell">
    <section class="workspace-hero psych-test-hero">
        <div class="workspace-topbar">
            <div>
                <div class="eyebrow">SDS Self-Rating Depression Scale</div>
                <h1>&#24515;&#29702;&#27979;&#35797;</h1>
                <p><%= workspaceUsername %>&#65292;&#35831;&#26681;&#25454;&#26368;&#36817;&#19968;&#21608;&#30340;&#30495;&#23454;&#24863;&#21463;&#23436;&#25104; 20 &#36947;&#39064;&#12290;&#32467;&#26524;&#20165;&#20379;&#33258;&#25105;&#35266;&#23519;&#21644;&#35760;&#24405;&#65292;&#19981;&#20195;&#26367;&#21307;&#29983;&#25110;&#24515;&#29702;&#21672;&#35810;&#24072;&#30340;&#19987;&#19994;&#35780;&#20272;&#12290;</p>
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
                    <p class="psych-progress-hint" data-psych-progress-hint>&#20174;&#31532;&#19968;&#39064;&#24320;&#22987;&#65292;&#25353;&#26368;&#36817;&#19968;&#21608;&#30340;&#30495;&#23454;&#24863;&#21463;&#36873;&#25321;&#31572;&#26696;&#12290;</p>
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
                <p class="psych-question-tip">&#35831;&#36873;&#25321;&#26368;&#36817;&#19968;&#21608;&#37324;&#26368;&#25509;&#36817;&#20320;&#29366;&#24577;&#30340;&#19968;&#39033;&#12290;</p>
                <div class="psych-option-list" data-psych-option-list></div>
                <div class="message-box info psych-inline-message" data-psych-inline-message>&#32467;&#26524;&#20250;&#33258;&#21160;&#20445;&#23384;&#21040;&#20320;&#30340;&#24037;&#20316;&#21488;&#65292;&#21487;&#31245;&#21518;&#32487;&#32493;&#23436;&#25104;&#12290;</div>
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
                        <div class="message-box info psych-result-note" data-psych-result-note>&#36825;&#20221;&#32467;&#26524;&#20027;&#35201;&#29992;&#20110;&#24110;&#21161;&#20320;&#35266;&#23519;&#36817;&#26399;&#29366;&#24577;&#65292;&#19981;&#20316;&#20026;&#20020;&#24202;&#35786;&#26029;&#32467;&#35770;&#12290;</div>
                    </div>
                </div>
            </section>

            <section class="workspace-card workspace-card-wide psych-guide-card">
                <header>
                    <div>
                        <div class="section-label">&#27979;&#35780;&#35828;&#26126;</div>
                        <h3>&#20316;&#31572;&#21069;&#21487;&#20197;&#20808;&#30475;&#19968;&#19979;</h3>
                    </div>
                </header>
                <div class="psych-guide-list">
                    <div class="support-note">&#35831;&#22522;&#20110;&#26368;&#36817;&#19968;&#21608;&#30340;&#25972;&#20307;&#24863;&#21463;&#20316;&#31572;&#65292;&#23613;&#37327;&#36873;&#25321;&#31532;&#19968;&#21453;&#24212;&#65292;&#19981;&#38656;&#35201;&#21453;&#22797;&#26039;&#37292;&#12290;</div>
                    <div class="support-note">&#33509;&#32467;&#26524;&#25552;&#31034;&#36817;&#26399;&#20302;&#33853;&#12289;&#26080;&#21161;&#25110;&#30561;&#30496;&#39135;&#27442;&#21464;&#21270;&#26126;&#26174;&#65292;&#24314;&#35758;&#23613;&#26089;&#21644;&#19987;&#19994;&#20154;&#22763;&#32842;&#19968;&#32842;&#12290;</div>
                    <div class="support-note">&#22914;&#26524;&#20320;&#29616;&#22312;&#24050;&#32463;&#20986;&#29616;&#24378;&#28872;&#30340;&#33258;&#20260;&#25110;&#36731;&#29983;&#24819;&#27861;&#65292;&#35831;&#19981;&#35201;&#21482;&#20572;&#30041;&#22312;&#27979;&#35797;&#32467;&#26524;&#65292;&#23613;&#24555;&#32852;&#31995;&#23478;&#20154;&#12289;&#26379;&#21451;&#25110;&#24403;&#22320;&#32039;&#24613;&#21307;&#30103;&#25903;&#25345;&#12290;</div>
                </div>
            </section>
        </div>
    </main>
</div>
