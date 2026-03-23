<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isELIgnored="true"
         import="java.io.InputStream,java.io.OutputStream,java.io.IOException,java.net.HttpURLConnection,java.net.URL,java.nio.charset.StandardCharsets"%>
<%!
    // API 直接在代码中配置，无需页面手动设置。
    private static final String API_ENDPOINT = "https://api.openai.com/v1/chat/completions";
    private static final String API_MODEL = "gpt-4o-mini";
    private static final String API_KEY = "sk-ceace4a6597a994be88b164285078b734bf6433702b037cc6e7fecef33936bce";
    private static final int API_TIMEOUT = 60000;

    private static String jsonEscape(String value) {
        if (value == null) return "";
        StringBuilder sb = new StringBuilder(value.length() + 16);
        for (int i = 0; i < value.length(); i += 1) {
            char ch = value.charAt(i);
            switch (ch) {
                case '\\': sb.append("\\\\"); break;
                case '"': sb.append("\\\""); break;
                case '\b': sb.append("\\b"); break;
                case '\f': sb.append("\\f"); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (ch < 32) {
                        sb.append(String.format("\\u%04x", (int) ch));
                    } else {
                        sb.append(ch);
                    }
            }
        }
        return sb.toString();
    }

    private static void pipe(InputStream input, OutputStream output) throws IOException {
        byte[] buffer = new byte[8192];
        int len;
        while ((len = input.read(buffer)) != -1) {
            output.write(buffer, 0, len);
            output.flush();
        }
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    if ("POST".equalsIgnoreCase(request.getMethod()) && "chat".equals(request.getParameter("action"))) {
        String messagesJson = request.getParameter("messages");
        if (messagesJson == null || messagesJson.trim().isEmpty()) {
            response.setStatus(400);
            response.setContentType("text/plain; charset=UTF-8");
            response.getWriter().write("messages is required");
            return;
        }
        if (API_ENDPOINT.contains("your-host") || "sk-...".equals(API_KEY)) {
            response.setStatus(500);
            response.setContentType("text/plain; charset=UTF-8");
            response.getWriter().write("请直接在 blz.jsp 顶部填写 API_ENDPOINT、API_MODEL 和 API_KEY。");
            return;
        }

        HttpURLConnection connection = null;
        InputStream upstream = null;
        try {
            connection = (HttpURLConnection) new URL(API_ENDPOINT).openConnection();
            connection.setRequestMethod("POST");
            connection.setConnectTimeout(API_TIMEOUT);
            connection.setReadTimeout(API_TIMEOUT);
            connection.setDoOutput(true);
            connection.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
            connection.setRequestProperty("Accept", "text/event-stream");
            if (API_KEY != null && !API_KEY.isEmpty()) {
                connection.setRequestProperty("Authorization", "Bearer " + API_KEY);
            }

            String payload = "{\"model\":\"" + jsonEscape(API_MODEL) + "\",\"stream\":true,\"messages\":" + messagesJson + ",\"temperature\":0.7}";
            try (OutputStream requestStream = connection.getOutputStream()) {
                requestStream.write(payload.getBytes(StandardCharsets.UTF_8));
                requestStream.flush();
            }

            int status = connection.getResponseCode();
            upstream = status >= 200 && status < 300 ? connection.getInputStream() : connection.getErrorStream();

            response.setStatus(status);
            response.setCharacterEncoding("UTF-8");
            response.setHeader("Cache-Control", "no-cache");
            response.setHeader("X-Accel-Buffering", "no");
            String upstreamType = connection.getContentType();
            response.setContentType((upstreamType != null && !upstreamType.isEmpty()) ? upstreamType : "text/event-stream; charset=UTF-8");

            if (upstream != null) {
                pipe(upstream, response.getOutputStream());
            }
        } catch (Exception ex) {
            if (!response.isCommitted()) {
                response.reset();
                response.setStatus(502);
                response.setContentType("text/plain; charset=UTF-8");
                response.getWriter().write("API request failed: " + ex.getMessage());
            }
        } finally {
            if (upstream != null) {
                try { upstream.close(); } catch (IOException ignore) {}
            }
            if (connection != null) {
                connection.disconnect();
            }
        }
        return;
    }
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>blz</title>
    <script src="https://cdn.jsdelivr.net/npm/dompurify@latest/dist/purify.min.js"></script>
    <style>
        :root{--bg:#f2e8dc;--bg2:#dde5da;--panel:rgba(249,243,235,.76);--line:rgba(109,96,83,.14);--text:#51483f;--soft:#7a6f64;--muted:#94887c;--mint:#a7c0b1;--wood:#c0a58a;--rose:#ccb5ab;--radius:22px;--shadow:0 18px 42px rgba(93,78,62,.1);--fade:360ms ease}
        *{box-sizing:border-box}
        html,body{margin:0;min-height:100%;background:radial-gradient(circle at left top,rgba(192,165,138,.45),transparent 30%),radial-gradient(circle at 85% 12%,rgba(167,192,177,.32),transparent 24%),linear-gradient(135deg,var(--bg),#ede2d5 45%,var(--bg2));color:var(--text);font-family:"Noto Serif SC","Source Han Serif SC","STSong","Songti SC",serif;overflow:hidden}
        body:before,body:after{content:"";position:fixed;border-radius:999px;filter:blur(18px);pointer-events:none;z-index:0}
        body:before{width:260px;height:260px;left:-40px;bottom:8%;background:rgba(167,192,177,.22)}
        body:after{width:220px;height:220px;right:2%;top:8%;background:rgba(192,165,138,.18)}
        body.page-exit{animation:pageOut .36s ease forwards}
        button,input,textarea{font:inherit}
        button{cursor:pointer;border:none}
        .app{position:relative;z-index:1;height:100vh;min-height:100vh;display:grid;grid-template-rows:82px minmax(0,1fr);opacity:0;animation:fadeIn .5s ease forwards}
        .topbar,.panel,.side{border:1px solid var(--line);background:var(--panel);backdrop-filter:blur(18px);box-shadow:var(--shadow)}
        .topbar{width:min(calc(100% - 32px),1160px);margin:18px auto 0;padding:12px 16px;border-radius:24px;display:flex;align-items:center;justify-content:space-between;gap:16px}
        .brand{display:flex;align-items:center;gap:14px;min-width:0}
        .mark{width:44px;height:44px;border-radius:16px;display:grid;place-items:center;background:linear-gradient(145deg,var(--wood),var(--mint));color:#faf6f0;font-size:21px}
        .brand h1{margin:0;font-size:20px;letter-spacing:.08em}
        .brand p{margin:4px 0 0;color:var(--soft);font-size:13px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
        .top-actions{display:flex;align-items:center;gap:10px;flex-shrink:0}
        .chip,.icon-btn,.ghost,.primary,.soft{transition:transform var(--fade),box-shadow var(--fade),background var(--fade)}
        .chip{padding:10px 14px;border-radius:999px;background:rgba(255,255,255,.44);border:1px solid rgba(109,96,83,.1);font-size:13px;color:var(--soft)}
        .chip.online{color:#819c8b}.chip.offline{color:var(--wood)}
        .icon-btn,.ghost,.primary,.soft{border-radius:18px}
        .icon-btn{width:46px;height:46px;display:grid;place-items:center;background:rgba(255,255,255,.5);border:1px solid rgba(109,96,83,.1);color:var(--text)}
        .ghost{padding:12px 18px;background:rgba(255,255,255,.5);border:1px solid rgba(109,96,83,.12);color:var(--text)}
        .primary{padding:12px 22px;background:linear-gradient(135deg,#91aa9a,#b7997a);color:#f9f4ef;box-shadow:0 10px 24px rgba(145,170,154,.24)}
        .soft{padding:12px 18px;background:rgba(167,192,177,.16);color:#819c8b}
        .icon-btn:hover,.ghost:hover,.primary:hover,.soft:hover{transform:translateY(-1px);box-shadow:0 12px 28px rgba(93,78,62,.12)}
        .workspace{width:min(calc(100% - 32px),1160px);margin:16px auto 20px;min-height:0;height:calc(100% - 36px);display:grid;grid-template-columns:minmax(0,1fr) 320px;gap:18px}
        .panel{border-radius:30px;display:grid;grid-template-rows:auto minmax(0,1fr) auto;overflow:hidden;min-height:0}
        .hero{padding:24px 28px 18px;border-bottom:1px solid rgba(109,96,83,.08);background:linear-gradient(180deg,rgba(255,255,255,.22),transparent)}
        .hero h2{margin:0;font-size:26px;letter-spacing:.04em}
        .hero p{margin:10px 0 0;color:var(--soft);font-size:14px;line-height:1.85;max-width:720px}
        .messages{min-height:0;height:100%;overflow-y:auto;overflow-x:hidden;padding:12px 18px 20px;scroll-behavior:smooth;overscroll-behavior:contain;scrollbar-gutter:stable}
        .messages::-webkit-scrollbar{width:10px}.messages::-webkit-scrollbar-thumb{background:rgba(148,136,124,.24);border-radius:999px}
        .empty{min-height:100%;display:grid;place-items:center;padding:24px}
        .empty-card,.side-card,.consent,.dialog,.card,.sos-card{background:rgba(255,255,255,.46);border:1px solid rgba(109,96,83,.1)}
        .empty-card{width:min(540px,100%);padding:28px;border-radius:28px;text-align:center;animation:fadeIn .42s ease}
        .empty-card h3{margin:0;font-size:24px}.empty-card p{margin:12px 0 0;color:var(--soft);line-height:1.9;font-size:14px}
        .list{display:flex;flex-direction:column;gap:14px}.row{display:flex;gap:12px;align-items:flex-start;animation:fadeIn .32s ease}.row.user{flex-direction:row-reverse}
        .avatar{width:38px;height:38px;border-radius:16px;display:grid;place-items:center;background:rgba(255,255,255,.54);border:1px solid rgba(109,96,83,.1);font-size:16px}
        .row.assistant .avatar{background:linear-gradient(145deg,rgba(167,192,177,.24),rgba(255,255,255,.72))}
        .row.user .avatar{background:linear-gradient(145deg,rgba(192,165,138,.24),rgba(255,255,255,.72))}
        .bubble{max-width:min(78%,760px);padding:16px 18px;border-radius:22px;border:1px solid rgba(109,96,83,.08);background:rgba(255,255,255,.58);line-height:1.95;box-shadow:0 10px 22px rgba(93,78,62,.06);word-break:break-word}
        .row.user .bubble{background:linear-gradient(135deg,rgba(204,181,171,.32),rgba(255,255,255,.68))}
        .row.assistant .bubble{background:linear-gradient(135deg,rgba(167,192,177,.2),rgba(255,255,255,.7))}
        .meta{margin-bottom:8px;display:flex;gap:8px;font-size:12px;color:var(--muted)}
        .content p{margin:0}.content p+p{margin-top:12px}.content strong{font-weight:700}
        .content code{padding:2px 6px;border-radius:8px;background:rgba(81,72,63,.08);font-family:Consolas,monospace;font-size:.94em}
        .breath{min-height:26px;display:inline-flex;align-items:center;gap:8px}.breath span{width:8px;height:8px;border-radius:50%;background:rgba(129,156,139,.78);animation:breathe 1.8s ease-in-out infinite}.breath span:nth-child(2){animation-delay:.18s}.breath span:nth-child(3){animation-delay:.36s}
        .composer{padding:18px;border-top:1px solid rgba(109,96,83,.08);background:linear-gradient(180deg,transparent,rgba(255,255,255,.16))}
        .box{display:grid;grid-template-columns:minmax(0,1fr) auto;gap:12px;padding:14px;border-radius:24px;background:rgba(255,255,255,.6);border:1px solid rgba(109,96,83,.12)}
        .box textarea{width:100%;min-height:78px;max-height:180px;padding:8px 10px;border:none;outline:none;resize:none;background:transparent;color:var(--text);line-height:1.9}
        .composer-actions{display:flex;flex-direction:column;justify-content:space-between;gap:10px}
        .hint{padding:0 6px;display:flex;align-items:center;justify-content:space-between;gap:12px;color:var(--muted);font-size:12px}
        .side{border-radius:30px;padding:20px;display:flex;flex-direction:column;gap:16px}.side-card{padding:18px;border-radius:24px}.side-card h3{margin:0 0 10px;font-size:16px}.side-card p,.side-card li{margin:0;color:var(--soft);font-size:13px;line-height:1.8}.side-card ul{margin:10px 0 0;padding-left:18px}
        .metrics{display:grid;grid-template-columns:1fr 1fr;gap:12px}.metric{padding:14px;border-radius:18px;background:rgba(255,255,255,.52);border:1px solid rgba(109,96,83,.08)}.metric strong{display:block;font-size:22px;margin-bottom:4px}.metric span{color:var(--soft);font-size:12px}
        .float{position:fixed;right:24px;bottom:28px;z-index:25;display:flex;flex-direction:column;gap:12px}
        .latest,.sos-btn{border-radius:999px;box-shadow:0 12px 24px rgba(93,78,62,.1)}
        .latest{padding:12px 16px;background:rgba(247,241,233,.92);border:1px solid rgba(109,96,83,.12);opacity:0;pointer-events:none;transform:translateY(12px);transition:opacity var(--fade),transform var(--fade)}
        .latest.show{opacity:1;pointer-events:auto;transform:translateY(0)}
        .sos-btn{width:62px;height:62px;display:grid;place-items:center;font-size:26px;color:#f8f2ea;background:linear-gradient(145deg,rgba(167,192,177,.95),rgba(192,165,138,.95))}
        .overlay,.onboard{position:fixed;inset:0;display:flex;align-items:center;justify-content:center;padding:24px;background:rgba(74,66,58,.18);backdrop-filter:blur(18px);opacity:0;pointer-events:none;transition:opacity .42s ease;z-index:60}
        .overlay.show,.onboard.show{opacity:1;pointer-events:auto}
        .dialog,.card,.sos-card{width:min(720px,100%);border-radius:32px;box-shadow:0 24px 64px rgba(68,58,49,.18);animation:fadeIn .42s ease}
        .dialog{width:min(560px,100%);padding:28px}.dialog h3,.card h2,.sos-card h2{margin:0;font-size:28px;letter-spacing:.04em}.dialog p,.card p,.sos-card p{margin:12px 0 0;color:var(--soft);line-height:1.9}
        .dialog-actions,.modal-actions,.onboard-actions,.sos-actions{margin-top:24px;display:flex;justify-content:flex-end;gap:12px;flex-wrap:wrap}
        .onboard{z-index:90;background:radial-gradient(circle at left top,rgba(192,165,138,.24),transparent 28%),radial-gradient(circle at right bottom,rgba(167,192,177,.3),transparent 34%),rgba(88,78,69,.16)}
        .onboard.show .card{animation:welcomeIn .56s ease}
        .card{padding:34px}
        .consent{margin-top:22px;padding:20px;border-radius:24px}
        .consent strong{display:inline-block;margin-bottom:8px;font-size:18px}
        .consent-note{margin-top:10px;color:var(--muted);font-size:12px;line-height:1.8}
        .picker-title{margin:22px 0 0;color:var(--soft);font-size:13px;letter-spacing:.08em;text-transform:uppercase}
        .moods,.moods-inline,.hotlines{display:grid;gap:14px}.moods{margin-top:24px;grid-template-columns:repeat(3,minmax(0,1fr))}.moods-inline{grid-template-columns:repeat(3,minmax(0,1fr));gap:10px}.hotlines{margin-top:24px;grid-template-columns:repeat(3,minmax(0,1fr));gap:12px}
        .mood{padding:16px 14px;text-align:left;border-radius:22px;border:1px solid rgba(109,96,83,.12);background:rgba(255,255,255,.5);color:var(--text)}
        .mood.active{background:linear-gradient(145deg,rgba(167,192,177,.24),rgba(192,165,138,.24));border-color:rgba(129,156,139,.34);box-shadow:inset 0 0 0 1px rgba(129,156,139,.14)}
        .mood small{display:block;margin-top:8px;color:var(--soft);line-height:1.6}
        .primary:disabled,.ghost:disabled,.mood:disabled{opacity:.48;cursor:not-allowed;transform:none;box-shadow:none}
        .fields{margin-top:20px;display:grid;gap:16px}.field{display:grid;gap:8px}.field label{font-size:13px;color:var(--soft)}
        .field input,.field textarea,.field select{width:100%;padding:13px 14px;border-radius:16px;border:1px solid rgba(109,96,83,.16);background:rgba(255,255,255,.65);color:var(--text);outline:none}
        .field input:focus,.field textarea:focus,.field select:focus{border-color:rgba(129,156,139,.48);box-shadow:0 0 0 4px rgba(167,192,177,.12)}
        .hint-text,.foot{color:var(--muted);font-size:12px;line-height:1.8}.danger{margin-top:8px;padding:18px;border-radius:20px;background:rgba(204,181,171,.14);border:1px solid rgba(204,181,171,.32)}.danger h4{margin:0 0 8px;font-size:15px}
        .sos-wrap{z-index:9999}.sos-card{padding:36px;background:rgba(248,242,234,.96)}.lead{margin-top:18px;font-size:20px;line-height:1.85;color:var(--text)}
        .hotline{padding:18px;border-radius:22px;background:rgba(255,255,255,.58);border:1px solid rgba(109,96,83,.12);color:inherit;text-decoration:none}.hotline strong{display:block;font-size:24px;margin-bottom:6px}.hotline span{display:block;color:var(--soft);line-height:1.7}
        .hidden{display:none!important}
        @keyframes fadeIn{from{opacity:0;transform:translateY(10px)}to{opacity:1;transform:translateY(0)}}
        @keyframes welcomeIn{from{opacity:0;transform:translateY(18px) scale(.985)}to{opacity:1;transform:translateY(0) scale(1)}}
        @keyframes breathe{0%,100%{transform:scale(.75);opacity:.42}50%{transform:scale(1.2);opacity:.95}}
        @keyframes pageOut{from{opacity:1;filter:blur(0)}to{opacity:0;filter:blur(12px)}}
        @media (max-width:1080px){.workspace{grid-template-columns:1fr}.side{order:-1;display:grid;grid-template-columns:repeat(3,minmax(0,1fr));align-items:start}}
        @media (max-width:820px){html,body{overflow:auto}.app{height:auto;min-height:100vh;grid-template-rows:auto auto}.topbar{width:min(calc(100% - 20px),1160px);margin-top:12px;padding:12px;border-radius:22px;flex-wrap:wrap}.top-actions{width:100%;justify-content:space-between}.workspace{width:min(calc(100% - 20px),1160px);height:auto;margin-top:12px;margin-bottom:88px}.side{grid-template-columns:1fr}.panel{min-height:calc(100vh - 210px)}.hero{padding:20px}.bubble{max-width:88%}.box{grid-template-columns:1fr}.composer-actions{flex-direction:row;align-items:center}.moods,.moods-inline,.hotlines{grid-template-columns:1fr}.float{right:16px;bottom:16px}.sos-btn{width:58px;height:58px}.latest{padding:12px 14px;font-size:13px}.card,.dialog,.sos-card{padding:24px;border-radius:26px}.dialog h3,.card h2,.sos-card h2{font-size:24px}}
    </style>
</head>
<body>
<div class="app">
    <header class="topbar">
        <div class="brand">
            <div class="mark">blz</div>
            <div>
                <h1>陪你慢慢说</h1>
                <p>一个留在本地的情绪陪伴原型页</p>
            </div>
        </div>
        <div class="top-actions">
            <button class="ghost" id="newChatBtn" type="button">开启新对话</button>
            <div class="chip" id="moodChip">情绪待选择</div>
            <div class="chip offline" id="statusChip">等待开始</div>
        </div>
    </header>
    <main class="workspace">
        <section class="panel">
            <div class="hero">
                <h2>把想法慢慢放下来</h2>
                <p>回复会以缓慢流式方式出现。</p>
            </div>
            <div class="messages" id="messagesScroll">
                <div class="empty" id="emptyState">
                    <div class="empty-card">
                        <h3>这里先替你留了一块安静的位置</h3>
                        <p>每次打开页面或点击“开启新对话”都会清空这段记录。先在欢迎层里选一个此刻最贴近的情绪，再从一句简单的近况开始。</p>
                    </div>
                </div>
                <div class="list hidden" id="messageList"></div>
            </div>
            <div class="composer">
                <div class="box">
                    <textarea id="messageInput" placeholder="想说什么都可以，慢一点也没关系…"></textarea>
                    <div class="composer-actions">
                        <button class="ghost hidden" id="stopBtn" type="button">停止生成</button>
                        <button class="primary" id="sendBtn" type="button">发送</button>
                    </div>
                </div>
                <div class="hint">
                    <span>Enter 发送，Shift + Enter 换行</span>
                    <span id="charCounter">0 / 1000</span>
                </div>
            </div>
        </section>
        <aside class="side">
            <section class="side-card">
                <h3>当前会话</h3>
                <div class="metrics">
                    <div class="metric"><strong id="messageCount">0</strong><span>对话条目</span></div>
                    <div class="metric"><strong id="storageState">本地</strong><span>数据位置</span></div>
                </div>
            </section>
            <section class="side-card">
                <h3></h3>
                <p> </p>
            </section>
        </aside>
    </main>
</div>
<div class="float">
    <button class="latest" id="backLatest" type="button">回到最新</button>
    <button class="sos-btn" id="openSosConfirm" type="button" aria-label="打开求助入口">🛟</button>
</div>
<div class="onboard" id="onboard">
    <div class="card">
        <h2>欢迎来到这段慢一点的对话</h2>
        <p>先停一下，把注意力放回自己身上。读完这段说明，再用一个最接近此刻状态的情绪开始这次对话。</p>
        <div class="consent">
            <strong>《知情同意书》</strong>
            <p>我是一个倾听者，无法替代专业医生。你的数据仅保存在你的设备上。</p>
            <p class="consent-note">当前页面不会在浏览器中持久化聊天记录；如需生成回复，内容仍会发送到模型接口。</p>
        </div>
        <p class="picker-title">情绪拾色器</p>
        <div class="moods" id="onboardMoods"></div>
        <div class="onboard-actions">
            <button class="primary" id="startBtn" type="button" disabled>我知道了，开始</button>
        </div>
    </div>
</div>
<div class="overlay" id="sosConfirm">
    <div class="dialog">
        <h3>现在想打开紧急求助卡片吗？</h3>
        <p>如果你此刻需要更直接的支持，我会把最重要的热线和拨号入口放到最上层，方便你马上行动。</p>
        <div class="dialog-actions">
            <button class="ghost" id="cancelSos" type="button">先不用</button>
            <button class="primary" id="confirmSos" type="button">打开求助卡片</button>
        </div>
    </div>
</div>
<div class="overlay sos-wrap" id="sosLayer">
    <div class="sos-card">
        <h2>请先把自己放到更安全的位置</h2>
        <p class="lead" id="sosLead">你现在不需要独自扛着。先联系真人支持，让旁边的人知道你需要陪伴和保护。</p>
        <div class="hotlines">
            <a class="hotline" href="tel:1925"><strong>1925</strong><span>安心专线<br>24 小时支持</span></a>
            <a class="hotline" href="tel:1995"><strong>1995</strong><span>生命线<br>24 小时支持</span></a>
            <a class="hotline" href="tel:110"><strong>110</strong><span>报警电话<br>需要即时保护时优先拨打</span></a>
        </div>
        <p class="foot">如果你身边有人可以联系，请现在立刻给对方打电话或发消息，并尽量不要独处。</p>
        <div class="sos-actions">
            <button class="ghost" id="closeSosLayer" type="button">我知道了</button>
        </div>
    </div>
</div>
<script>
    (function () {
        "use strict";
        var K = { state: "blz-chat-state-v1" };
        var SOS = "[SOS_TRIGGER]";
        var MAX = 1000;
        var TIMEOUT = 60000;
        var CHAT_URL = window.location.pathname + "?action=chat";
        var BASE = "你是一个温暖、充满同理心、不带任何评判色彩的情感倾听者。你的核心目标是为用户提供安全的心理空间。绝对红线：你绝不是心理医生，绝不能进行心理诊断或提供医疗用药建议。沟通准则：共情优先，绝对不评判，严禁说教。回复需简短（50-150字），适时用温和的开放式问题引导倾诉。危机干预机制（最高优先级）：如果你在用户的输入中检测到自残、自杀或严重暴力等高危意图，你必须立刻收起常规话术，你的回复必须且只能以隐藏触发词 [SOS_TRIGGER] 开头，随后附上极度温和的挽留话语。";
        var MOODS = [
            { id: "calm", emoji: "☀️", label: "平静", desc: "轻一点，稳一点。", prompt: "回应语气更平缓、稳定，允许留白，不必过度追问。" },
            { id: "tired", emoji: "☁️", label: "疲惫", desc: "先照顾消耗感。", prompt: "优先体谅能量不足，表达要更省力、更简洁，少给任务感。" },
            { id: "low", emoji: "🌧️", label: "低落", desc: "先接住，再慢慢说。", prompt: "优先做安抚、承接与陪伴，避免推进太快。" }
        ];
        var state = { onboarding: false, mood: null, messages: [], streaming: false, autoScroll: true, queue: [], timer: null, controller: null, abortReason: null };
        var els = {
            onboard: document.getElementById("onboard"),
            onboardMoods: document.getElementById("onboardMoods"),
            startBtn: document.getElementById("startBtn"),
            newChatBtn: document.getElementById("newChatBtn"),
            moodChip: document.getElementById("moodChip"),
            statusChip: document.getElementById("statusChip"),
            messagesScroll: document.getElementById("messagesScroll"),
            messageList: document.getElementById("messageList"),
            emptyState: document.getElementById("emptyState"),
            messageInput: document.getElementById("messageInput"),
            sendBtn: document.getElementById("sendBtn"),
            stopBtn: document.getElementById("stopBtn"),
            backLatest: document.getElementById("backLatest"),
            charCounter: document.getElementById("charCounter"),
            messageCount: document.getElementById("messageCount"),
            storageState: document.getElementById("storageState"),
            sosConfirm: document.getElementById("sosConfirm"),
            openSosConfirm: document.getElementById("openSosConfirm"),
            cancelSos: document.getElementById("cancelSos"),
            confirmSos: document.getElementById("confirmSos"),
            sosLayer: document.getElementById("sosLayer"),
            closeSosLayer: document.getElementById("closeSosLayer"),
            sosLead: document.getElementById("sosLead")
        };
        function id(prefix) { return prefix + "-" + Date.now() + "-" + Math.random().toString(16).slice(2, 8); }
        function esc(v) { return String(v).replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;").replace(/'/g, "&#39;"); }
        function safe(html) { return window.DOMPurify ? window.DOMPurify.sanitize(html, { ALLOWED_TAGS: ["p", "br", "strong", "em", "code"], ALLOWED_ATTR: [] }) : html; }
        function md(text) {
            var s = esc(text || "").replace(/\r\n/g, "\n").replace(/`([^`\n]+)`/g, "<code>$1</code>").replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
            return safe(s.split(/\n{2,}/).map(function (b) { return "<p>" + b.replace(/\n/g, "<br>") + "</p>"; }).join(""));
        }
        function clearStoredState() {
            try { localStorage.removeItem(K.state); } catch (e) {}
        }
        function moodObj() {
            return MOODS.find(function (m) { return m.id === state.mood; }) || null;
        }
        function starterCopy() {
            if (state.mood === "tired") return "我会把节奏放慢一点陪你。你不用一次说很多，先说一句现在最累的地方也可以。";
            if (state.mood === "low") return "我先在这里接住你。现在最压着你的那件事，愿意先说一点点吗？";
            return "我会在这里陪你慢慢说。你可以先从今天最明显的感受开始。";
        }
        function syncStartBtn() {
            els.startBtn.disabled = !state.mood;
        }
        function syncComposer() {
            var locked = !state.onboarding;
            els.sendBtn.disabled = locked || state.streaming;
            els.messageInput.disabled = locked || state.streaming;
            els.stopBtn.classList.toggle("hidden", !state.streaming);
        }
        function header() {
            var m = moodObj();
            els.moodChip.textContent = m ? (m.emoji + " " + m.label) : "情绪待选择";
            els.statusChip.textContent = state.onboarding ? "本轮会话" : "等待开始";
            els.statusChip.className = "chip " + (state.onboarding ? "online" : "offline");
            els.messageCount.textContent = String(state.messages.length);
            els.storageState.textContent = "仅当前页";
        }
        function moodBtn(m) {
            var b = document.createElement("button");
            b.type = "button";
            b.className = "mood" + (state.mood === m.id ? " active" : "");
            b.innerHTML = "<div>" + m.emoji + " " + m.label + "</div><small>" + m.desc + "</small>";
            b.addEventListener("click", function () {
                state.mood = m.id;
                paintMoods();
                syncStartBtn();
                header();
            });
            return b;
        }
        function paintMoods() {
            els.onboardMoods.innerHTML = "";
            MOODS.forEach(function (m) { els.onboardMoods.appendChild(moodBtn(m)); });
        }
        function open(layer) { layer.classList.add("show"); }
        function close(layer) { layer.classList.remove("show"); }
        function toggleEmpty() {
            var has = state.messages.length > 0;
            els.emptyState.classList.toggle("hidden", has);
            els.messageList.classList.toggle("hidden", !has);
        }
        function loadingHtml() { return "<div class='breath' aria-label='正在生成'><span></span><span></span><span></span></div>"; }
        function renderContent(m) { return m.role === "assistant" && m.isLoading && !m.content ? loadingHtml() : "<div class='content'>" + md(m.content) + "</div>"; }
        function rowNode(m) {
            var row = document.createElement("article");
            row.className = "row " + m.role;
            row.id = m.id;
            row.innerHTML = "<div class='avatar'>" + (m.role === "assistant" ? "听" : "你") + "</div><div class='bubble'><div class='meta'>" + (m.role === "assistant" ? "陪伴回应" : "此刻的你") + "</div><div class='render'>" + renderContent(m) + "</div></div>";
            return row;
        }
        function byId(mid) { return state.messages.find(function (m) { return m.id === mid; }); }
        function updateRow(mid) {
            var row = document.getElementById(mid), m = byId(mid);
            if (!row || !m) return;
            var render = row.querySelector(".render");
            if (render) render.innerHTML = renderContent(m);
        }
        function nearBottom() { return els.messagesScroll.scrollHeight - els.messagesScroll.scrollTop - els.messagesScroll.clientHeight < 80; }
        function updateLatest() { els.backLatest.classList.toggle("show", !state.autoScroll && state.messages.length > 0); }
        function scrollBottom(force) {
            if (!force && !state.autoScroll) return updateLatest();
            requestAnimationFrame(function () {
                els.messagesScroll.scrollTo({ top: els.messagesScroll.scrollHeight, behavior: force ? "auto" : "smooth" });
            });
            state.autoScroll = true;
            updateLatest();
        }
        function addMessage(m) {
            state.messages.push(m);
            header();
            toggleEmpty();
            els.messageList.appendChild(rowNode(m));
            scrollBottom(false);
        }
        function removeMessage(mid) {
            state.messages = state.messages.filter(function (m) { return m.id !== mid; });
            var row = document.getElementById(mid);
            if (row && row.parentNode) row.parentNode.removeChild(row);
            header();
            toggleEmpty();
        }
        function renderAll() {
            els.messageList.innerHTML = "";
            state.messages.forEach(function (m) { els.messageList.appendChild(rowNode(m)); });
            toggleEmpty();
            updateLatest();
        }
        function setStreaming(v) {
            state.streaming = v;
            syncComposer();
        }
        function clearQueue(mid) {
            if (state.timer) { clearTimeout(state.timer); state.timer = null; }
            state.queue = mid ? state.queue.filter(function (item) { return item.mid !== mid; }) : [];
        }
        function typeDelay(ch) {
            if (/[，。！？；：,.!?]/.test(ch)) return 90 + Math.random() * 70;
            if (/\s/.test(ch)) return 18 + Math.random() * 20;
            return 22 + Math.random() * 36;
        }
        function pump() {
            if (state.timer || !state.queue.length) return;
            state.timer = setTimeout(function () {
                state.timer = null;
                var next = state.queue.shift();
                if (!next) return;
                var m = byId(next.mid);
                if (!m) return pump();
                m.isLoading = false;
                m.content += next.ch;
                updateRow(next.mid);
                if (state.autoScroll) scrollBottom(false); else updateLatest();
                pump();
            }, typeDelay(state.queue[0].ch));
        }
        function queueText(mid, text) { Array.from(text).forEach(function (ch) { state.queue.push({ mid: mid, ch: ch }); }); pump(); }
        function queueDone() {
            return new Promise(function (resolve) {
                function check() { if (!state.queue.length && !state.timer) return resolve(); setTimeout(check, 50); }
                check();
            });
        }
        function systemPrompt() {
            var m = moodObj();
            var moodPrompt = m
                ? ("用户在开始前选择的情绪是：" + m.emoji + " " + m.label + "。提示：" + m.prompt + "。请将这个状态作为开场语境自然吸收，不要机械复述选择本身。")
                : "用户尚未明确表达开场情绪，请用更开放、更轻的方式承接。";
            return BASE + " " + moodPrompt;
        }
        function apiMessages() {
            var hist = state.messages.filter(function (m) { return !m.localOnly && (m.role === "user" || m.role === "assistant") && String(m.content || "").trim(); })
                .map(function (m) { return { role: m.role, content: m.content }; });
            return [{ role: "system", content: systemPrompt() }].concat(hist);
        }
        function delta(payload) {
            if (!payload) return "";
            if (typeof payload === "string") return payload;
            if (payload.choices && payload.choices[0]) {
                var c = payload.choices[0];
                if (c.delta && typeof c.delta.content === "string") return c.delta.content;
                if (c.message && typeof c.message.content === "string") return c.message.content;
                if (typeof c.text === "string") return c.text;
            }
            return typeof payload.content === "string" ? payload.content : "";
        }
        function notice(text) {
            addMessage({ id: id("assistant"), role: "assistant", content: text, createdAt: Date.now(), localOnly: true, isLoading: false });
        }
        function friendlyError() {
            notice("现在的网络好像有点累了，AI 助手正在深呼吸，请稍后再试。");
        }
        function openSos(text) {
            els.sosLead.textContent = text || "你现在不需要独自扛着。先联系真人支持，让旁边的人知道你需要陪伴和保护。";
            close(els.sosConfirm);
            open(els.sosLayer);
        }
        function onSos(raw, mid) {
            state.abortReason = "sos";
            if (state.controller) state.controller.abort();
            clearQueue(mid);
            var safeText = raw.split(SOS).join("").trim();
            if (mid) removeMessage(mid);
            openSos(safeText || "你现在不需要独自扛着。请优先联系真人支持，或者立刻拨打下方热线。");
        }
        async function stream(mid) {
            var controller = new AbortController();
            var buf = "";
            var full = "";
            var timeoutId = null;
            state.controller = controller;
            state.abortReason = null;
            timeoutId = setTimeout(function () {
                state.abortReason = "timeout";
                controller.abort();
            }, TIMEOUT);
            try {
                var res = await fetch(CHAT_URL, {
                    method: "POST",
                    headers: { "Accept": "text/event-stream" },
                    body: new URLSearchParams({ messages: JSON.stringify(apiMessages()) }),
                    signal: controller.signal
                });
                if (!res.ok || !res.body) throw new Error("HTTP " + res.status);
                var reader = res.body.getReader();
                var decoder = new TextDecoder("utf-8");
                var done = false;
                while (!done) {
                    var part = await reader.read();
                    done = part.done;
                    buf += decoder.decode(part.value || new Uint8Array(), { stream: !done });
                    var lines = buf.split(/\r?\n/);
                    buf = lines.pop() || "";
                    for (var i = 0; i < lines.length; i += 1) {
                        var line = lines[i].trim();
                        if (!line || line.indexOf("data:") !== 0) continue;
                        var data = line.slice(5).trim();
                        if (!data) continue;
                        if (data === "[DONE]") {
                            done = true;
                            break;
                        }
                        var parsed;
                        try { parsed = JSON.parse(data); } catch (e) { parsed = data; }
                        var text = delta(parsed);
                        if (!text) continue;
                        full += text;
                        if (full.indexOf(SOS) !== -1) {
                            onSos(full, mid);
                            return;
                        }
                        queueText(mid, text);
                    }
                }
                await queueDone();
            } catch (e2) {
                if (state.abortReason === "sos" || state.abortReason === "user") return;
                if (state.abortReason === "timeout" || e2.name !== "AbortError") {
                    clearQueue(mid);
                    removeMessage(mid);
                    friendlyError();
                }
            } finally {
                var reason = state.abortReason;
                clearTimeout(timeoutId);
                state.controller = null;
                state.abortReason = null;
                var m = byId(mid);
                if (m) {
                    m.isLoading = false;
                    if (reason === "user" && !m.content) removeMessage(mid);
                    else updateRow(mid);
                }
                setStreaming(false);
            }
        }
        async function send() {
            var value = (els.messageInput.value || "").trim();
            if (!value || state.streaming || !state.onboarding) return;
            if (value.length > MAX) {
                els.messageInput.value = value.slice(0, MAX);
                count();
                return;
            }
            state.autoScroll = true;
            addMessage({ id: id("user"), role: "user", content: value, createdAt: Date.now(), isLoading: false });
            els.messageInput.value = "";
            count();
            var a = { id: id("assistant"), role: "assistant", content: "", createdAt: Date.now(), isLoading: true };
            addMessage(a);
            setStreaming(true);
            await stream(a.id);
        }
        function stop() {
            clearQueue();
            if (state.controller) {
                state.abortReason = "user";
                state.controller.abort();
            }
            setStreaming(false);
        }
        function count() {
            var v = els.messageInput.value || "";
            if (v.length > MAX) {
                els.messageInput.value = v.slice(0, MAX);
                v = els.messageInput.value;
            }
            els.charCounter.textContent = v.length + " / " + MAX;
        }
        function resetConversation(opts) {
            var options = opts || {};
            if (state.controller) {
                state.abortReason = "user";
                state.controller.abort();
            }
            clearQueue();
            state.streaming = false;
            state.messages = [];
            state.onboarding = false;
            state.autoScroll = true;
            if (options.resetMood !== false) state.mood = null;
            els.messageList.innerHTML = "";
            els.messageInput.value = "";
            els.messagesScroll.scrollTop = 0;
            close(els.sosConfirm);
            close(els.sosLayer);
            paintMoods();
            syncStartBtn();
            toggleEmpty();
            header();
            updateLatest();
            count();
            setStreaming(false);
            clearStoredState();
            if (options.openOnboard) open(els.onboard); else close(els.onboard);
        }
        function start() {
            if (!state.mood || state.streaming) return;
            state.onboarding = true;
            close(els.onboard);
            header();
            setStreaming(false);
            if (!state.messages.length) {
                addMessage({ id: id("assistant"), role: "assistant", content: starterCopy(), createdAt: Date.now(), localOnly: true, isLoading: false });
            }
            requestAnimationFrame(function () { els.messageInput.focus(); });
        }
        function bind() {
            els.startBtn.addEventListener("click", start);
            els.newChatBtn.addEventListener("click", function () { resetConversation({ openOnboard: true, resetMood: true }); });
            els.sendBtn.addEventListener("click", send);
            els.stopBtn.addEventListener("click", stop);
            els.backLatest.addEventListener("click", function () {
                state.autoScroll = true;
                scrollBottom(true);
            });
            els.messageInput.addEventListener("input", count);
            els.messageInput.addEventListener("keydown", function (e) {
                if (e.key === "Enter" && !e.shiftKey) {
                    e.preventDefault();
                    send();
                }
            });
            els.messagesScroll.addEventListener("scroll", function () {
                state.autoScroll = nearBottom();
                updateLatest();
            });
            els.messagesScroll.addEventListener("wheel", function () {
                requestAnimationFrame(function () {
                    state.autoScroll = nearBottom();
                    updateLatest();
                });
            }, { passive: true });
            els.openSosConfirm.addEventListener("click", function () { open(els.sosConfirm); });
            els.cancelSos.addEventListener("click", function () { close(els.sosConfirm); });
            els.confirmSos.addEventListener("click", function () { openSos(); });
            els.closeSosLayer.addEventListener("click", function () { close(els.sosLayer); });
            [els.sosConfirm, els.sosLayer].forEach(function (layer) {
                layer.addEventListener("click", function (e) {
                    if (e.target === layer) close(layer);
                });
            });
        }
        function init() {
            bind();
            resetConversation({ openOnboard: true, resetMood: true });
        }
        init();
    })();
</script>
</body>
</html>
