<%
String workspaceUsername = (String) request.getAttribute("workspaceUsername");
%>
<div class="workspace-shell">
    <section class="workspace-hero">
        <div class="workspace-topbar">
            <div>
                <div class="eyebrow">Healing Workspace</div>
                <h1>&#27426;&#36814;&#22238;&#26469;&#65292;<%= workspaceUsername %></h1>
                <p>&#36825;&#37324;&#26159;&#20320;&#30340;&#20010;&#20154;&#30103;&#24840;&#24037;&#20316;&#21488;&#65306;&#24773;&#32490;&#31614;&#21040;&#12289;&#21628;&#21560;&#32451;&#20064;&#12289;&#35760;&#24405;&#21644;&#35745;&#21010;&#37117;&#20250;&#22312;&#36825;&#37324;&#25345;&#32493;&#27784;&#28096;&#12290;</p>
            </div>
            <div class="section-actions">
                <a class="link-btn link-ghost" href="index.jsp">&#36820;&#22238;&#23448;&#32593;</a>
                <a class="link-btn link-ghost" href="resources.jsp">&#36164;&#28304;&#20013;&#24515;</a>
                <a class="link-btn link-secondary" href="chat.jsp?new=1">&#24320;&#21551;&#26032;&#23545;&#35805;</a>
                <% if ("admin".equals(workspaceUsername)) { %>
                <a class="link-btn link-ghost" href="admin.jsp">&#31649;&#29702;&#39029;</a>
                <% } %>
                <a class="link-btn link-primary" href="logout.jsp">&#36864;&#20986;&#30331;&#24405;</a>
            </div>
        </div>

        <div class="workspace-stats">
            <div class="metric-card warm">
                <span>&#24050;&#23436;&#25104;&#35745;&#21010;</span>
                <strong data-completed-count>0</strong>
                <p>&#25226;&#24674;&#22797;&#25286;&#25104;&#21487;&#20197;&#23436;&#25104;&#30340;&#23567;&#21160;&#20316;&#12290;</p>
            </div>
            <div class="metric-card cool">
                <span>&#24773;&#32490;&#31614;&#21040;&#27425;&#25968;</span>
                <strong data-mood-count>0</strong>
                <p>&#19981;&#26159;&#20026;&#20102;&#25171;&#21345;&#65292;&#32780;&#26159;&#20026;&#20102;&#26356;&#20102;&#35299;&#33258;&#24049;&#12290;</p>
            </div>
            <div class="metric-card purple">
                <span>&#35760;&#24405;&#29366;&#24577;</span>
                <strong data-journal-state>&#23578;&#26410;&#20445;&#23384;&#35760;&#24405;</strong>
                <p>&#19968;&#27573;&#25991;&#23383;&#65292;&#20063;&#21487;&#20197;&#25104;&#20026;&#29031;&#39038;&#33258;&#24049;&#30340;&#24320;&#22987;&#12290;</p>
            </div>
        </div>
    </section>

    <main class="workspace-main">
        <div class="workspace-grid">
            <section class="workspace-card">
                <header>
                    <div>
                        <div class="section-label">Step 01</div>
                        <h3>&#20170;&#26085;&#24773;&#32490;&#31614;&#21040;</h3>
                    </div>
                </header>
                <p data-mood-status>&#20170;&#22825;&#36824;&#27809;&#26377;&#31614;&#21040;&#65292;&#20808;&#36873;&#19968;&#20010;&#26368;&#25509;&#36817;&#20320;&#29366;&#24577;&#30340;&#35789;&#12290;</p>
                <div class="mood-grid">
                    <button class="mood-btn" type="button" data-mood="calm" data-label="&#24179;&#38745;">&#24179;&#38745;</button>
                    <button class="mood-btn" type="button" data-mood="tired" data-label="&#30130;&#24811;">&#30130;&#24811;</button>
                    <button class="mood-btn" type="button" data-mood="anxious" data-label="&#28966;&#34385;">&#28966;&#34385;</button>
                    <button class="mood-btn" type="button" data-mood="low" data-label="&#20302;&#33853;">&#20302;&#33853;</button>
                    <button class="mood-btn" type="button" data-mood="hopeful" data-label="&#26377;&#24076;&#26395;">&#26377;&#24076;&#26395;</button>
                </div>
            </section>

            <section class="workspace-card">
                <header>
                    <div>
                        <div class="section-label">Step 02</div>
                        <h3>1 &#20998;&#38047;&#21628;&#21560;&#32451;&#20064;</h3>
                    </div>
                </header>
                <div class="breathing-box">
                    <div class="breathing-ring" data-breathing-time>60</div>
                    <div>
                        <p data-breathing-hint>&#21560;&#27668; 4 &#31186;&#12289;&#20572;&#20303; 2 &#31186;&#12289;&#21628;&#27668; 4 &#31186;&#65292;&#36319;&#30528;&#33410;&#22863;&#24930;&#19979;&#26469;&#12290;</p>
                        <button class="btn btn-primary" type="button" data-breathing-start>&#24320;&#22987;&#32451;&#20064;</button>
                    </div>
                </div>
            </section>

            <section class="workspace-card">
                <header>
                    <div>
                        <div class="section-label">Step 03</div>
                        <h3>&#30103;&#24840;&#35760;&#24405;</h3>
                    </div>
                </header>
                <label class="field">
                    <span>&#20170;&#22825;&#26368;&#38656;&#35201;&#34987;&#29031;&#39038;&#30340;&#19968;&#20214;&#20107;</span>
                    <textarea data-journal-input placeholder="&#20363;&#22914;&#65306;&#25105;&#20170;&#22825;&#24456;&#32047;&#65292;&#20294;&#25105;&#24895;&#24847;&#20808;&#35753;&#33258;&#24049;&#20241;&#24687; 15 &#20998;&#38047;&#12290;"></textarea>
                </label>
                <div class="journal-meta">
                    <span data-journal-time>&#36824;&#27809;&#26377;&#20445;&#23384;&#35760;&#24405;</span>
                    <button class="btn btn-secondary" type="button" data-journal-save>&#20445;&#23384;&#35760;&#24405;</button>
                </div>
            </section>

            <section class="workspace-card">
                <header>
                    <div>
                        <div class="section-label">Step 04</div>
                        <h3>&#20170;&#26085;&#25903;&#25345;&#35745;&#21010;</h3>
                    </div>
                </header>
                <div class="plan-input-row">
                    <input type="text" data-plan-input placeholder="&#28155;&#21152;&#19968;&#20010;&#20170;&#22825;&#33021;&#20570;&#21040;&#30340;&#23567;&#35745;&#21010;">
                    <button class="btn btn-primary" type="button" data-plan-add>&#28155;&#21152;</button>
                </div>
                <ul class="plan-list" data-plan-list></ul>
            </section>

            <section class="workspace-card workspace-card-wide assessment-card">
                <header>
                    <div>
                        <div class="section-label">Step 05</div>
                        <h3>&#24515;&#29702;&#27979;&#35797;</h3>
                    </div>
                    <a class="link-btn link-secondary" href="psych-test.jsp">&#36827;&#20837;&#27979;&#35797;</a>
                </header>
                <div class="assessment-panel">
                    <div class="assessment-copy">
                        <p>&#21442;&#32771; SDS &#25233;&#37057;&#33258;&#35780;&#37327;&#34920;&#35774;&#35745;&#65292;&#20849; 20 &#36947;&#39064;&#65292;&#25353;&#26368;&#36817;&#19968;&#21608;&#30340;&#30495;&#23454;&#24863;&#21463;&#36873;&#25321;&#26368;&#25509;&#36817;&#30340;&#19968;&#39033;&#65292;&#36890;&#24120; 5 &#20998;&#38047;&#24038;&#21491;&#21487;&#20197;&#23436;&#25104;&#12290;</p>
                        <div class="assessment-tags">
                            <span class="assessment-tag">20 &#39064;&#37327;&#34920;</span>
                            <span class="assessment-tag">4 &#32423;&#39057;&#29575;&#35780;&#20998;</span>
                            <span class="assessment-tag">&#32467;&#26524;&#33258;&#21160;&#20445;&#23384;</span>
                        </div>
                    </div>
                    <div class="assessment-result">
                        <div class="assessment-score" data-psych-dashboard-score>&#26410;&#24320;&#22987;</div>
                        <strong data-psych-dashboard-status>&#36824;&#27809;&#26377;&#23436;&#25104;&#26368;&#36817;&#19968;&#27425;&#27979;&#35780;</strong>
                        <span class="soft-label" data-psych-dashboard-time>&#28857;&#20987;&#36827;&#20837;&#21363;&#21487;</span>
                        <div class="assessment-history">
                            <div class="section-label">&#26368;&#36817; 5 &#27425;</div>
                            <ul class="assessment-history-list" data-psych-dashboard-history>
                                <li class="assessment-history-empty">&#26242;&#26080;&#27979;&#35797;&#35760;&#24405;</li>
                            </ul>
                        </div>
                    </div>
                </div>
            </section>

            <section class="workspace-card workspace-card-wide emotion-tree-card">
                <header>
                    <div>
                        <div class="section-label">Step 06</div>
                        <h3>&#24773;&#32490;&#26641;</h3>
                    </div>
                    <button class="link-btn link-ghost tree-add-link" type="button" data-tree-add-trigger>&#26032;&#22686;&#26641;&#21494;&#35760;&#24405;</button>
                </header>
                <div class="tree-metrics">
                    <article class="tree-metric">
                        <strong data-tree-total>0</strong>
                        <span>&#29255;&#24773;&#32490;&#26641;&#21494;</span>
                    </article>
                    <article class="tree-metric">
                        <strong data-tree-latest>&#36824;&#27809;&#26377;&#35760;&#24405;</strong>
                        <span>&#26368;&#36817;&#19968;&#27425;&#35760;&#24405;</span>
                    </article>
                </div>
                <p class="tree-summary" data-tree-summary>&#20808;&#28857;&#19968;&#19979;&#26641;&#19978;&#30340;&#35760;&#24405;&#21494;&#65292;&#20026;&#20170;&#22825;&#25346;&#19978;&#19968;&#29255;&#26032;&#30340;&#24773;&#32490;&#26641;&#21494;&#12290;</p>
                <div class="emotion-tree-stage">
                    <div class="emotion-tree-scene" data-tree-scene>
                        <img class="emotion-tree-image" src="assets/images/tree.png" alt="&#24773;&#32490;&#26641;">
                        <div class="tree-leaf-layer" data-tree-leaf-layer></div>
                        <div class="tree-effects-layer" data-tree-effects-layer></div>
                    </div>
                </div>
                <div class="tree-legend">
                    <span class="tree-legend-item mood-calm">&#24179;&#38745;</span>
                    <span class="tree-legend-item mood-tired">&#30130;&#24811;</span>
                    <span class="tree-legend-item mood-anxious">&#28966;&#34385;</span>
                    <span class="tree-legend-item mood-low">&#20302;&#33853;</span>
                    <span class="tree-legend-item mood-hopeful">&#26377;&#24076;&#26395;</span>
                </div>
            </section>

            <section class="workspace-card">
                <header>
                    <div>
                        <div class="section-label">&#24555;&#25463;&#20837;&#21475;</div>
                        <h3>&#32487;&#32493;&#27983;&#35272;&#20854;&#20182;&#27169;&#22359;</h3>
                    </div>
                </header>
                <div class="resource-list">
                    <a class="resource-chip" href="programs.jsp">
                        <span>&#26597;&#30475;&#30103;&#24840;&#26041;&#26696;</span>
                    </a>
                    <a class="resource-chip" href="resources.jsp">
                        <span>&#26597;&#30475;&#36164;&#28304;&#20013;&#24515;</span>
                    </a>
                    <a class="resource-chip" href="psych-test.jsp">
                        <span>&#36827;&#20837;&#24515;&#29702;&#27979;&#35797;</span>
                    </a>
                    <a class="resource-chip" href="chat.jsp?new=1">
                        <span>&#24320;&#21551;&#26032;&#23545;&#35805;</span>
                    </a>
                </div>
            </section>
        </div>
    </main>

    <div class="tree-modal" data-tree-modal hidden>
        <div class="tree-modal-backdrop" data-tree-modal-close></div>
        <div class="tree-modal-card" role="dialog" aria-modal="true" aria-labelledby="treeModalTitle">
            <div class="tree-modal-head">
                <div>
                    <div class="section-label">Emotion Leaf</div>
                    <h3 id="treeModalTitle" data-tree-modal-title>&#35760;&#24405;&#19968;&#29255;&#26641;&#21494;</h3>
                </div>
                <button class="tree-close-btn" type="button" data-tree-modal-close aria-label="&#20851;&#38381;&#24773;&#32490;&#26641;&#24377;&#31383;">&#215;</button>
            </div>
            <form class="form-stack" data-tree-form>
                <label class="field">
                    <span>&#26085;&#26399;</span>
                    <input type="date" data-tree-date required>
                </label>
                <label class="field">
                    <span>&#24773;&#32490;</span>
                    <select data-tree-mood required>
                        <option value="calm">&#24179;&#38745;</option>
                        <option value="tired">&#30130;&#24811;</option>
                        <option value="anxious">&#28966;&#34385;</option>
                        <option value="low">&#20302;&#33853;</option>
                        <option value="hopeful">&#26377;&#24076;&#26395;</option>
                    </select>
                </label>
                <div class="tree-modal-actions">
                    <button class="btn btn-ghost" type="button" data-tree-modal-close>&#21462;&#28040;</button>
                    <button class="btn btn-primary" type="submit">&#20445;&#23384;&#26641;&#21494;</button>
                </div>
            </form>
        </div>
    </div>

    <div class="tree-context-menu" data-tree-menu hidden>
        <button class="tree-menu-btn" type="button" data-tree-delete>&#21024;&#38500;&#36825;&#29255;&#26641;&#21494;</button>
    </div>
</div>
