<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%!
    private String escapeHtml(String value) {
        if (value == null) {
            return "";
        }

        return value
            .replace("&", "&amp;")
            .replace("<", "&lt;")
            .replace(">", "&gt;")
            .replace("\"", "&quot;")
            .replace("'", "&#39;");
    }

    private String escapeJs(String value) {
        if (value == null) {
            return "";
        }

        return value
            .replace("\\", "\\\\")
            .replace("\"", "\\\"")
            .replace("\r", "")
            .replace("\n", "\\n");
    }
%>
<%
request.setCharacterEncoding("UTF-8");
boolean loggedIn = Boolean.TRUE.equals(session.getAttribute("loggedIn"));
String sessionUsername = loggedIn ? String.valueOf(session.getAttribute("username")) : "guest";
if (sessionUsername == null || sessionUsername.trim().isEmpty()) {
    sessionUsername = "guest";
}
String displayName = loggedIn ? sessionUsername : "访客";
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>心情疗愈 | 简洁聊天</title>
    <style>
        :root {
            --chat-bg: linear-gradient(180deg, #f6f1e8 0%, #eef2f5 100%);
            --chat-panel: rgba(255, 255, 255, 0.82);
            --chat-panel-strong: rgba(255, 255, 255, 0.94);
            --chat-border: rgba(23, 48, 66, 0.1);
            --chat-text: #173042;
            --chat-muted: #66788b;
            --chat-primary: #2e7d72;
            --chat-primary-dark: #205f57;
            --chat-user: linear-gradient(135deg, #d9efe8, #b9ddd4);
            --chat-assistant: rgba(255, 255, 255, 0.94);
            --chat-shadow: 0 24px 56px rgba(18, 38, 58, 0.12);
            --chat-shadow-soft: 0 12px 28px rgba(18, 38, 58, 0.08);
            --chat-radius-xl: 30px;
            --chat-radius-lg: 22px;
            --chat-radius-md: 18px;
        }

        * {
            box-sizing: border-box;
        }

        html,
        body {
            height: 100%;
            margin: 0;
        }

        body {
            font-family: "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
            background:
                radial-gradient(circle at top left, rgba(216, 138, 69, 0.14), transparent 24%),
                radial-gradient(circle at right 18%, rgba(46, 125, 114, 0.14), transparent 22%),
                var(--chat-bg);
            color: var(--chat-text);
            overflow: hidden;
        }

        button,
        textarea,
        input {
            font: inherit;
        }

        a {
            color: inherit;
            text-decoration: none;
        }

        .chat-shell {
            width: min(1180px, calc(100% - 32px));
            height: 100vh;
            margin: 0 auto;
            padding: 18px 0 20px;
            display: grid;
            grid-template-rows: auto minmax(0, 1fr);
            gap: 16px;
        }

        .chat-topbar,
        .chat-panel {
            border: 1px solid var(--chat-border);
            background: var(--chat-panel);
            backdrop-filter: blur(18px);
            box-shadow: var(--chat-shadow-soft);
        }

        .chat-topbar {
            border-radius: 26px;
            padding: 14px 18px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 18px;
        }

        .chat-brand {
            display: inline-flex;
            align-items: center;
            gap: 12px;
            min-width: 0;
        }

        .chat-brand-mark {
            width: 44px;
            height: 44px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            border-radius: 16px;
            background: linear-gradient(135deg, var(--chat-primary), #d88a45);
            color: #fff;
            font-weight: 700;
            box-shadow: var(--chat-shadow-soft);
        }

        .chat-brand-copy {
            display: grid;
            gap: 3px;
        }

        .chat-brand-copy strong {
            font-size: 1.04rem;
            font-weight: 700;
        }

        .chat-brand-copy span {
            color: var(--chat-muted);
            font-size: 0.9rem;
        }

        .chat-actions {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
            justify-content: flex-end;
        }

        .chat-btn {
            border: 1px solid transparent;
            border-radius: 999px;
            padding: 11px 18px;
            cursor: pointer;
            transition: transform 180ms ease, box-shadow 180ms ease, background 180ms ease, color 180ms ease;
        }

        .chat-btn:hover {
            transform: translateY(-1px);
            box-shadow: 0 12px 26px rgba(18, 38, 58, 0.1);
        }

        .chat-btn-light {
            background: rgba(255, 255, 255, 0.78);
            border-color: rgba(23, 48, 66, 0.1);
            color: var(--chat-text);
        }

        .chat-btn-primary {
            background: var(--chat-primary);
            color: #fff;
        }

        .chat-btn-primary:hover {
            background: var(--chat-primary-dark);
        }

        .chat-btn-danger {
            background: rgba(180, 35, 24, 0.08);
            color: #b42318;
            border-color: rgba(180, 35, 24, 0.1);
        }

        .chat-panel {
            min-height: 0;
            border-radius: var(--chat-radius-xl);
            overflow: hidden;
            display: grid;
            grid-template-rows: minmax(0, 1fr) auto;
        }

        .chat-scroll {
            min-height: 0;
            overflow-y: auto;
            overflow-x: hidden;
            padding: 24px 22px 18px;
            scroll-behavior: smooth;
            overscroll-behavior: contain;
            scrollbar-gutter: stable;
        }

        .chat-scroll::-webkit-scrollbar {
            width: 10px;
        }

        .chat-scroll::-webkit-scrollbar-thumb {
            border-radius: 999px;
            background: rgba(102, 120, 139, 0.22);
        }

        .chat-empty {
            min-height: 100%;
            display: grid;
            place-items: center;
        }

        .chat-empty-card {
            width: min(440px, 100%);
            padding: 28px 26px;
            border-radius: 28px;
            border: 1px solid rgba(23, 48, 66, 0.08);
            background: rgba(255, 255, 255, 0.76);
            text-align: center;
            box-shadow: var(--chat-shadow-soft);
        }

        .chat-empty-card h1 {
            margin: 0 0 10px;
            font-size: 1.8rem;
        }

        .chat-empty-card p {
            margin: 0;
            color: var(--chat-muted);
            line-height: 1.85;
        }

        .chat-empty.hidden {
            display: none;
        }

        .chat-list {
            display: grid;
            gap: 14px;
            align-content: start;
        }

        .chat-item {
            display: flex;
            gap: 12px;
            align-items: flex-end;
            opacity: 0;
            transform: translateY(18px) scale(0.98);
            animation: messageIn 260ms ease forwards;
        }

        .chat-item.user {
            justify-content: flex-end;
        }

        .chat-avatar {
            width: 38px;
            height: 38px;
            border-radius: 14px;
            flex: 0 0 38px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 0.95rem;
            font-weight: 700;
            color: var(--chat-text);
            background: rgba(255, 255, 255, 0.88);
            border: 1px solid rgba(23, 48, 66, 0.08);
        }

        .chat-item.user .chat-avatar {
            background: rgba(46, 125, 114, 0.12);
            color: var(--chat-primary-dark);
        }

        .chat-bubble-wrap {
            max-width: min(76%, 780px);
            display: grid;
            gap: 6px;
        }

        .chat-item.user .chat-bubble-wrap {
            justify-items: end;
        }

        .chat-meta {
            font-size: 0.78rem;
            color: var(--chat-muted);
            padding: 0 4px;
        }

        .chat-bubble {
            padding: 14px 16px;
            border-radius: 22px;
            border: 1px solid rgba(23, 48, 66, 0.08);
            box-shadow: var(--chat-shadow-soft);
            line-height: 1.82;
            white-space: pre-wrap;
            word-break: break-word;
            background: var(--chat-assistant);
        }

        .chat-item.user .chat-bubble {
            background: var(--chat-user);
        }

        .chat-item.typing .chat-bubble {
            min-width: 86px;
        }

        .typing-dots {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            min-height: 18px;
        }

        .typing-dots span {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: rgba(46, 125, 114, 0.72);
            animation: typingPulse 1.2s ease-in-out infinite;
        }

        .typing-dots span:nth-child(2) {
            animation-delay: 0.16s;
        }

        .typing-dots span:nth-child(3) {
            animation-delay: 0.32s;
        }

        .chat-composer {
            padding: 16px 18px 18px;
            border-top: 1px solid rgba(23, 48, 66, 0.08);
            background: rgba(255, 255, 255, 0.46);
        }

        .chat-composer-box {
            display: grid;
            grid-template-columns: minmax(0, 1fr) auto;
            gap: 14px;
            align-items: end;
            padding: 14px;
            border-radius: 24px;
            background: var(--chat-panel-strong);
            border: 1px solid rgba(23, 48, 66, 0.08);
            box-shadow: var(--chat-shadow-soft);
        }

        .chat-input {
            width: 100%;
            min-height: 56px;
            max-height: 168px;
            border: none;
            outline: none;
            resize: none;
            background: transparent;
            color: var(--chat-text);
            line-height: 1.85;
        }

        .chat-composer-actions {
            display: grid;
            justify-items: end;
            gap: 10px;
        }

        .chat-counter {
            color: var(--chat-muted);
            font-size: 0.82rem;
            padding-right: 4px;
        }

        .chat-btn:disabled {
            opacity: 0.56;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }

        @keyframes messageIn {
            from {
                opacity: 0;
                transform: translateY(18px) scale(0.98);
            }
            to {
                opacity: 1;
                transform: translateY(0) scale(1);
            }
        }

        @keyframes typingPulse {
            0%,
            100% {
                opacity: 0.35;
                transform: translateY(0);
            }
            50% {
                opacity: 1;
                transform: translateY(-2px);
            }
        }

        @media (max-width: 860px) {
            body {
                overflow: auto;
            }

            .chat-shell {
                width: min(100%, calc(100% - 18px));
                height: auto;
                min-height: 100vh;
                padding: 10px 0 14px;
            }

            .chat-topbar {
                padding: 12px 14px;
                border-radius: 22px;
                flex-direction: column;
                align-items: stretch;
            }

            .chat-actions {
                justify-content: stretch;
            }

            .chat-actions > * {
                flex: 1 1 auto;
                text-align: center;
            }

            .chat-panel {
                min-height: calc(100vh - 150px);
            }

            .chat-bubble-wrap {
                max-width: 88%;
            }

            .chat-composer-box {
                grid-template-columns: 1fr;
            }

            .chat-composer-actions {
                grid-auto-flow: column;
                justify-content: space-between;
                align-items: center;
            }
        }

        @media (max-width: 520px) {
            .chat-scroll {
                padding: 18px 14px 14px;
            }

            .chat-empty-card {
                padding: 22px 18px;
            }

            .chat-empty-card h1 {
                font-size: 1.45rem;
            }

            .chat-avatar {
                width: 34px;
                height: 34px;
                flex-basis: 34px;
            }

            .chat-bubble-wrap {
                max-width: 92%;
            }

            .chat-composer {
                padding: 12px;
            }
        }
    </style>
</head>
<body>
    <div class="chat-shell">
        <header class="chat-topbar">
            <a class="chat-brand" href="<%= loggedIn ? "dashboard.jsp" : "index.jsp" %>">
                <span class="chat-brand-mark">心</span>
                <span class="chat-brand-copy">
                    <strong>心情疗愈</strong>
                    <span><%= escapeHtml(displayName) %>，现在可以开始对话</span>
                </span>
            </a>

            <div class="chat-actions">
                <a class="chat-btn chat-btn-light" href="index.jsp">首页</a>
                <% if (loggedIn) { %>
                <a class="chat-btn chat-btn-light" href="dashboard.jsp">工作台</a>
                <% } else { %>
                <a class="chat-btn chat-btn-light" href="login.jsp">登录</a>
                <% } %>
                <button class="chat-btn chat-btn-light" id="newConversationBtn" type="button">新对话</button>
                <button class="chat-btn chat-btn-danger" id="clearHistoryBtn" type="button">清除聊天记录</button>
            </div>
        </header>

        <section class="chat-panel">
            <div class="chat-scroll" id="messageScroller">
                <div class="chat-empty" id="emptyState">
                    <div class="chat-empty-card">
                        <h1>从一句近况开始</h1>
                        <p>把你现在最想说的一句话发出来就可以。这里支持历史记录滚动查看，也可以随时开始新的对话。</p>
                    </div>
                </div>
                <div class="chat-list" id="messageList" aria-live="polite"></div>
            </div>

            <form class="chat-composer" id="composerForm">
                <div class="chat-composer-box">
                    <textarea
                        class="chat-input"
                        id="messageInput"
                        placeholder="输入你现在想说的话，Enter 发送，Shift + Enter 换行"
                        maxlength="2000"
                    ></textarea>
                    <div class="chat-composer-actions">
                        <span class="chat-counter" id="charCounter">0 / 2000</span>
                        <button class="chat-btn chat-btn-primary" id="sendButton" type="submit">发送</button>
                    </div>
                </div>
            </form>
        </section>
    </div>

    <script>
        const CHAT_CONTEXT = {
            userName: "<%= escapeJs(sessionUsername) %>",
            displayName: "<%= escapeJs(displayName) %>",
            isLoggedIn: <%= loggedIn ? "true" : "false" %>,
            storageKey: "emotional-support-chat:" + "<%= escapeJs(sessionUsername) %>"
        };

        const MODEL_API_CONFIG = {
            endpoint: "",
            apiKey: "",
            model: "",
            systemPrompt: "\u4f60\u662f\u4e00\u4f4d\u6e29\u548c\u3001\u514b\u5236\u3001\u9f13\u52b1\u8868\u8fbe\u7684\u5fc3\u7406\u652f\u6301\u52a9\u624b\u3002\u8bf7\u907f\u514d\u533b\u7597\u8bca\u65ad\uff0c\u7528\u7b80\u6d01\u81ea\u7136\u7684\u4e2d\u6587\u56de\u5e94\u3002"
        };

        const elements = {
            list: document.getElementById("messageList"),
            empty: document.getElementById("emptyState"),
            scroller: document.getElementById("messageScroller"),
            form: document.getElementById("composerForm"),
            input: document.getElementById("messageInput"),
            counter: document.getElementById("charCounter"),
            sendButton: document.getElementById("sendButton"),
            clearButton: document.getElementById("clearHistoryBtn"),
            newConversationButton: document.getElementById("newConversationBtn")
        };

        let messages = [];
        let isSending = false;

        function buildId() {
            return "msg-" + Date.now() + "-" + Math.random().toString(36).slice(2, 8);
        }

        function readMessages() {
            try {
                const raw = window.localStorage.getItem(CHAT_CONTEXT.storageKey);
                if (!raw) {
                    return [];
                }

                const parsed = JSON.parse(raw);
                if (!Array.isArray(parsed)) {
                    return [];
                }

                return parsed
                    .map(item => ({
                        id: String(item.id || buildId()),
                        role: item.role === "assistant" ? "assistant" : "user",
                        content: String(item.content || "").trim(),
                        time: Number(item.time || Date.now())
                    }))
                    .filter(item => item.content);
            } catch (error) {
                return [];
            }
        }

        function writeMessages() {
            window.localStorage.setItem(CHAT_CONTEXT.storageKey, JSON.stringify(messages));
        }

        function updateCounter() {
            elements.counter.textContent = elements.input.value.length + " / 2000";
        }

        function autoResizeInput() {
            elements.input.style.height = "0px";
            elements.input.style.height = Math.min(elements.input.scrollHeight, 168) + "px";
        }

        function formatTime(time) {
            return new Intl.DateTimeFormat("zh-CN", {
                hour: "2-digit",
                minute: "2-digit",
                hour12: false
            }).format(new Date(time));
        }

        function createMessageNode(message) {
            const row = document.createElement("article");
            row.className = "chat-item " + message.role;

            const avatar = document.createElement("div");
            avatar.className = "chat-avatar";
            avatar.textContent = message.role === "assistant" ? "AI" : CHAT_CONTEXT.displayName.slice(0, 1);

            const wrap = document.createElement("div");
            wrap.className = "chat-bubble-wrap";

            const meta = document.createElement("div");
            meta.className = "chat-meta";
            meta.textContent = (message.role === "assistant" ? "\u966a\u4f34\u52a9\u624b" : CHAT_CONTEXT.displayName) + " · " + formatTime(message.time);

            const bubble = document.createElement("div");
            bubble.className = "chat-bubble";
            bubble.textContent = message.content;

            wrap.appendChild(meta);
            wrap.appendChild(bubble);

            if (message.role === "user") {
                row.appendChild(wrap);
                row.appendChild(avatar);
            } else {
                row.appendChild(avatar);
                row.appendChild(wrap);
            }

            return row;
        }

        function createTypingNode() {
            const row = document.createElement("article");
            row.className = "chat-item assistant typing";

            const avatar = document.createElement("div");
            avatar.className = "chat-avatar";
            avatar.textContent = "AI";

            const wrap = document.createElement("div");
            wrap.className = "chat-bubble-wrap";

            const meta = document.createElement("div");
            meta.className = "chat-meta";
            meta.textContent = "\u966a\u4f34\u52a9\u624b · \u6b63\u5728\u8f93\u5165";

            const bubble = document.createElement("div");
            bubble.className = "chat-bubble";

            const dots = document.createElement("div");
            dots.className = "typing-dots";
            dots.innerHTML = "<span></span><span></span><span></span>";
            bubble.appendChild(dots);

            wrap.appendChild(meta);
            wrap.appendChild(bubble);
            row.appendChild(avatar);
            row.appendChild(wrap);
            return row;
        }

        function scrollToBottom(smooth) {
            elements.scroller.scrollTo({
                top: elements.scroller.scrollHeight,
                behavior: smooth ? "smooth" : "auto"
            });
        }

        function renderMessages(shouldScroll) {
            elements.list.innerHTML = "";

            messages.forEach(message => {
                elements.list.appendChild(createMessageNode(message));
            });

            elements.empty.classList.toggle("hidden", messages.length > 0);

            if (shouldScroll) {
                scrollToBottom(messages.length > 1);
            }
        }

        function setSendingState(nextState) {
            isSending = nextState;
            elements.sendButton.disabled = nextState;
            elements.input.disabled = nextState;
            elements.clearButton.disabled = nextState;
            elements.newConversationButton.disabled = nextState;
        }

        function buildLocalReply(userText) {
            const text = String(userText || "").trim();
            const prompt = text.replace(/\s+/g, " ").slice(0, 28);
            const intro = "\u6211\u770b\u5230\u4f60\u5df2\u7ecf\u628a\u8fd9\u53e5\u8bdd\u53d1\u51fa\u6765\u4e86\uff0c\u8fd9\u672c\u8eab\u5c31\u662f\u4e00\u4e2a\u5f00\u59cb\u3002";
            const echo = prompt
                ? "\u4f60\u521a\u521a\u63d0\u5230\u201c" + prompt + "\u201d\u3002"
                : "\u6211\u5728\u8fd9\u91cc\u966a\u4f60\u6162\u6162\u8bf4\u3002";
            const next = "\u73b0\u5728\u5148\u4e0d\u7528\u6025\u7740\u4e00\u6b21\u60f3\u6e05\u5168\u90e8\uff0c\u6211\u4eec\u53ef\u4ee5\u5148\u4ece\u6700\u771f\u5b9e\u7684\u611f\u53d7\u8bf4\u8d77\u3002\u5982\u679c\u4f60\u613f\u610f\uff0c\u53ef\u4ee5\u7ee7\u7eed\u8bf4\u8bf4\u73b0\u5728\u6700\u56f0\u6270\u4f60\u7684\u90a3\u4e00\u70b9\u3002";
            return intro + "\n\n" + echo + "\n\n" + next;
        }

        function normalizeAssistantReply(data, userText) {
            if (typeof data === "string" && data.trim()) {
                return data.trim();
            }

            if (data && typeof data === "object") {
                if (data.reply && String(data.reply).trim()) {
                    return String(data.reply).trim();
                }

                if (data.output_text && String(data.output_text).trim()) {
                    return String(data.output_text).trim();
                }

                if (Array.isArray(data.choices) && data.choices[0] && data.choices[0].message && data.choices[0].message.content) {
                    return String(data.choices[0].message.content).trim();
                }
            }

            return buildLocalReply(userText);
        }

        async function callModelApi(history) {
            const latestUserMessage = history[history.length - 1];

            if (!MODEL_API_CONFIG.endpoint || !MODEL_API_CONFIG.model) {
                await new Promise(resolve => window.setTimeout(resolve, 680));
                return buildLocalReply(latestUserMessage ? latestUserMessage.content : "");
            }

            const apiMessages = [
                { role: "system", content: MODEL_API_CONFIG.systemPrompt },
                ...history.map(item => ({
                    role: item.role === "assistant" ? "assistant" : "user",
                    content: item.content
                }))
            ];

            const headers = {
                "Content-Type": "application/json"
            };

            if (MODEL_API_CONFIG.apiKey) {
                headers.Authorization = "Bearer " + MODEL_API_CONFIG.apiKey;
            }

            const response = await fetch(MODEL_API_CONFIG.endpoint, {
                method: "POST",
                headers,
                body: JSON.stringify({
                    model: MODEL_API_CONFIG.model,
                    messages: apiMessages,
                    temperature: 0.8
                })
            });

            if (!response.ok) {
                throw new Error("Model API request failed: " + response.status);
            }

            const data = await response.json();
            return normalizeAssistantReply(data, latestUserMessage ? latestUserMessage.content : "");
        }

        async function sendMessage(content) {
            const userMessage = {
                id: buildId(),
                role: "user",
                content,
                time: Date.now()
            };

            messages.push(userMessage);
            writeMessages();
            renderMessages(true);

            elements.input.value = "";
            updateCounter();
            autoResizeInput();
            setSendingState(true);

            const typingNode = createTypingNode();
            elements.list.appendChild(typingNode);
            elements.empty.classList.add("hidden");
            scrollToBottom(true);

            try {
                const replyText = await callModelApi(messages);
                typingNode.remove();

                messages.push({
                    id: buildId(),
                    role: "assistant",
                    content: replyText,
                    time: Date.now()
                });
                writeMessages();
                renderMessages(true);
            } catch (error) {
                typingNode.remove();

                messages.push({
                    id: buildId(),
                    role: "assistant",
                    content: "\u5f53\u524d\u6682\u65f6\u65e0\u6cd5\u8fde\u63a5\u5916\u90e8\u6a21\u578b\u63a5\u53e3\u3002\u4f60\u53ef\u4ee5\u5148\u7ee7\u7eed\u628a\u611f\u53d7\u8bf4\u51fa\u6765\uff0c\u7b49\u628a API \u63a5\u4e0a\u540e\uff0c\u8fd9\u91cc\u5c31\u4f1a\u8fd4\u56de\u771f\u5b9e\u6a21\u578b\u56de\u590d\u3002",
                    time: Date.now()
                });
                writeMessages();
                renderMessages(true);
            } finally {
                setSendingState(false);
                elements.input.focus();
            }
        }

        function clearMessages() {
            messages = [];
            window.localStorage.removeItem(CHAT_CONTEXT.storageKey);
            renderMessages(false);
            elements.input.focus();
        }

        function handleNewConversationFromQuery() {
            const currentUrl = new URL(window.location.href);
            if (currentUrl.searchParams.get("new") !== "1") {
                return;
            }

            clearMessages();
            currentUrl.searchParams.delete("new");
            const cleanUrl = currentUrl.pathname + (currentUrl.searchParams.toString() ? "?" + currentUrl.searchParams.toString() : "");
            window.history.replaceState({}, "", cleanUrl);
        }

        elements.form.addEventListener("submit", async event => {
            event.preventDefault();

            if (isSending) {
                return;
            }

            const value = elements.input.value.trim();
            if (!value) {
                elements.input.focus();
                return;
            }

            await sendMessage(value);
        });

        elements.input.addEventListener("input", () => {
            updateCounter();
            autoResizeInput();
        });

        elements.input.addEventListener("keydown", event => {
            if (event.key === "Enter" && !event.shiftKey) {
                event.preventDefault();
                elements.form.requestSubmit();
            }
        });

        elements.clearButton.addEventListener("click", () => {
            if (!messages.length) {
                elements.input.focus();
                return;
            }

            if (window.confirm("\u786e\u8ba4\u6e05\u9664\u5f53\u524d\u804a\u5929\u8bb0\u5f55\u5417\uff1f")) {
                clearMessages();
            }
        });

        elements.newConversationButton.addEventListener("click", () => {
            window.location.href = "chat.jsp?new=1";
        });

        window.addEventListener("storage", event => {
            if (event.key === CHAT_CONTEXT.storageKey) {
                messages = readMessages();
                renderMessages(false);
            }
        });

        messages = readMessages();
        handleNewConversationFromQuery();
        messages = readMessages();
        renderMessages(false);
        updateCounter();
        autoResizeInput();
        elements.input.focus();
    </script>
</body>
</html>
