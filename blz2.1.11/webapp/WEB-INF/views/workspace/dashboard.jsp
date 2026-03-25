<%
String workspaceUsername = (String) request.getAttribute("workspaceUsername");
%>
<div class="workspace-shell">
    <section class="workspace-hero">
        <div class="workspace-topbar">
            <div>
                <div class="eyebrow">Healing Workspace</div>
                <h1>欢迎回来，<%= workspaceUsername %></h1>
                <p>这里是你的个人疗愈工作台：情绪签到、呼吸练习、记录和计划都会在这里持续沉淀。</p>
            </div>
            <div class="section-actions">
                <a class="link-btn link-ghost" href="index.jsp">返回官网</a>
                <a class="link-btn link-ghost" href="resources.jsp">资源中心</a>
                <a class="link-btn link-secondary" href="chat.jsp?new=1">开启新对话</a>
                <% if ("admin".equals(workspaceUsername)) { %>
                <a class="link-btn link-ghost" href="admin.jsp">管理页</a>
                <% } %>
                <a class="link-btn link-primary" href="logout.jsp">退出登录</a>
            </div>
        </div>

        <div class="workspace-stats">
            <div class="metric-card warm">
                <span>已完成计划</span>
                <strong data-completed-count>0</strong>
                <p>把恢复拆成可以完成的小动作。</p>
            </div>
            <div class="metric-card cool">
                <span>情绪签到次数</span>
                <strong data-mood-count>0</strong>
                <p>不是为了打卡，而是为了更了解自己。</p>
            </div>
            <div class="metric-card purple">
                <span>记录状态</span>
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
                    <button class="mood-btn" type="button" data-mood="hopeful" data-label="有希望">有希望</button>
                </div>
            </section>

            <section class="workspace-card">
                <header>
                    <div>
                        <div class="section-label">Step 02</div>
                        <h3>1 分钟呼吸练习</h3>
                    </div>
                </header>
                <div class="breathing-box">
                    <div class="breathing-ring" data-breathing-time>60</div>
                    <div>
                        <p data-breathing-hint>吸气 4 秒、停住 2 秒、呼气 4 秒，跟着节奏慢下来。</p>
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

            <section class="workspace-card workspace-card-wide assessment-card">
                <header>
                    <div>
                        <div class="section-label">Step 05</div>
                        <h3>心理测试</h3>
                    </div>
                    <a class="link-btn link-secondary" href="psych-test.jsp">进入测试</a>
                </header>
                <div class="assessment-panel">
                    <div class="assessment-copy">
                        <p>参考 SDS 抑郁自评量表设计，共 20 道题，按最近一周的真实感受选择最接近的一项，通常 5 分钟左右可以完成。</p>
                        <div class="assessment-tags">
                            <span class="assessment-tag">20 题量表</span>
                            <span class="assessment-tag">4 级频率评分</span>
                            <span class="assessment-tag">结果自动保存</span>
                        </div>
                    </div>
                    <div class="assessment-result">
                        <div class="assessment-score" data-psych-dashboard-score>未开始</div>
                        <strong data-psych-dashboard-status>还没有完成最近一次测评</strong>
                        <span class="soft-label" data-psych-dashboard-time>点击进入后即可开始作答</span>
                        <p data-psych-dashboard-copy>结果用于自我观察与记录，不替代专业诊断；若近期长期低落，请考虑寻求专业支持。</p>
                    </div>
                    <div class="assessment-actions">
                        <a class="btn btn-primary" href="psych-test.jsp">开始心理测试</a>
                        <a class="btn btn-ghost" href="resources.jsp">查看支持资源</a>
                    </div>
                </div>
            </section>

            <section class="workspace-card workspace-card-wide emotion-tree-card">
                <header>
                    <div>
                        <div class="section-label">Step 06</div>
                        <h3>情绪树</h3>
                    </div>
                    <button class="link-btn link-ghost tree-add-link" type="button" data-tree-add-trigger>新增树叶记录</button>
                </header>
                <div class="tree-metrics">
                    <article class="tree-metric">
                        <strong data-tree-total>0</strong>
                        <span>片情绪树叶</span>
                    </article>
                    <article class="tree-metric">
                        <strong data-tree-latest>还没有记录</strong>
                        <span>最近一次记录</span>
                    </article>
                </div>
                <p class="tree-summary" data-tree-summary>先点一下树上的记录叶，为今天挂上一片新的情绪树叶。</p>
                <div class="emotion-tree-stage">
                    <div class="emotion-tree-scene" data-tree-scene>
                        <img class="emotion-tree-image" src="assets/images/tree.png" alt="情绪树">
                        <div class="tree-leaf-layer" data-tree-leaf-layer></div>
                        <div class="tree-effects-layer" data-tree-effects-layer></div>
                    </div>
                </div>
                <div class="tree-legend">
                    <span class="tree-legend-item mood-calm">平静</span>
                    <span class="tree-legend-item mood-tired">疲惫</span>
                    <span class="tree-legend-item mood-anxious">焦虑</span>
                    <span class="tree-legend-item mood-low">低落</span>
                    <span class="tree-legend-item mood-hopeful">有希望</span>
                </div>
            </section>

            <section class="workspace-card">
                <header>
                    <div>
                        <div class="section-label">支持提示</div>
                        <h3>给自己的提醒</h3>
                    </div>
                </header>
                <div class="support-note">
                    疗愈更像节奏调整和持续照顾，而不是一次性完成所有任务。你不需要一口气做很多，只需要今天愿意开始一点点。
                </div>
            </section>

            <section class="workspace-card">
                <header>
                    <div>
                        <div class="section-label">快捷入口</div>
                        <h3>继续浏览其他模块</h3>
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
                    <a class="resource-chip" href="psych-test.jsp">
                        <span>进入心理测试</span>
                        <span class="soft-label">SDS 20 题自评</span>
                    </a>
                    <a class="resource-chip" href="chat.jsp?new=1">
                        <span>开启新对话</span>
                        <span class="soft-label">进入简洁聊天页</span>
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
                    <h3 id="treeModalTitle" data-tree-modal-title>记录一片树叶</h3>
                </div>
                <button class="tree-close-btn" type="button" data-tree-modal-close aria-label="关闭情绪树弹窗">×</button>
            </div>
            <form class="form-stack" data-tree-form>
                <label class="field">
                    <span>日期</span>
                    <input type="date" data-tree-date required>
                </label>
                <label class="field">
                    <span>情绪</span>
                    <select data-tree-mood required>
                        <option value="calm">平静</option>
                        <option value="tired">疲惫</option>
                        <option value="anxious">焦虑</option>
                        <option value="low">低落</option>
                        <option value="hopeful">有希望</option>
                    </select>
                </label>
                <div class="message-box info tree-form-hint">
                    每片树叶代表一天的主要情绪。若选择了已经记录过的日期，会覆盖那一天原来的树叶。
                </div>
                <div class="tree-modal-actions">
                    <button class="btn btn-ghost" type="button" data-tree-modal-close>取消</button>
                    <button class="btn btn-primary" type="submit">保存树叶</button>
                </div>
            </form>
        </div>
    </div>

    <div class="tree-context-menu" data-tree-menu hidden>
        <button class="tree-menu-btn" type="button" data-tree-delete>删除这片树叶</button>
    </div>
</div>
