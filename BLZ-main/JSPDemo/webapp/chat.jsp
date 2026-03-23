<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
    import="java.util.*,java.net.*,java.io.*,java.nio.charset.StandardCharsets,java.util.regex.*" %>
<%!
private static final String CHAT_SESSION_KEY = "chatHistory";
private static final String CHAT_ACTIVE_REQUEST_KEY = "chatActiveRequestId";
private static final String CHAT_STOP_REQUEST_KEY = "chatStopRequestId";
private static final String API_ENDPOINT = "https://api.openai.com/v1/chat/completions";
private static final String API_MODEL = "gpt-4o-mini";
private static final String API_KEY = "sk-ceace4a6597a994be88b164285078b734bf6433702b037cc6e7fecef33936bce";
private static final String API_PROJECT = System.getenv("OPENAI_PROJECT_ID");
private static final String API_ORGANIZATION = System.getenv("OPENAI_ORGANIZATION_ID");
private static final int MAX_HISTORY_MESSAGES = 20;
private static final String SYSTEM_PROMPT =
    "你是站内中文 AI 助手，回答要自然、清晰、简洁，优先给出直接可执行的建议。";

private static class ModelResult {
    String reply;
    boolean stopped;
}

private Map<String, String> createMessage(String role, String content) {
    Map<String, String> item = new HashMap<String, String>();
    item.put("role", role);
    item.put("content", content);
    return item;
}

private void trimHistory(List<Map<String, String>> history) {
    while (history.size() > MAX_HISTORY_MESSAGES) {
        history.remove(0);
    }
}

private String escapeHtml(String value) {
    if (value == null) {
        return "";
    }

    StringBuilder builder = new StringBuilder();
    for (int i = 0; i < value.length(); i++) {
        char ch = value.charAt(i);
        switch (ch) {
            case '&':
                builder.append("&amp;");
                break;
            case '<':
                builder.append("&lt;");
                break;
            case '>':
                builder.append("&gt;");
                break;
            case '"':
                builder.append("&quot;");
                break;
            case '\'':
                builder.append("&#39;");
                break;
            default:
                builder.append(ch);
                break;
        }
    }
    return builder.toString();
}

private String jsonEscape(String value) {
    if (value == null) {
        return "";
    }

    StringBuilder builder = new StringBuilder();
    for (int i = 0; i < value.length(); i++) {
        char ch = value.charAt(i);
        switch (ch) {
            case '"':
                builder.append("\\\"");
                break;
            case '\\':
                builder.append("\\\\");
                break;
            case '\b':
                builder.append("\\b");
                break;
            case '\f':
                builder.append("\\f");
                break;
            case '\n':
                builder.append("\\n");
                break;
            case '\r':
                builder.append("\\r");
                break;
            case '\t':
                builder.append("\\t");
                break;
            default:
                if (ch < 32) {
                    String hex = Integer.toHexString(ch);
                    builder.append("\\u");
                    for (int pad = hex.length(); pad < 4; pad++) {
                        builder.append('0');
                    }
                    builder.append(hex);
                } else {
                    builder.append(ch);
                }
                break;
        }
    }
    return builder.toString();
}

private String unescapeJson(String value) {
    if (value == null) {
        return "";
    }

    StringBuilder builder = new StringBuilder();
    boolean escaping = false;

    for (int i = 0; i < value.length(); i++) {
        char ch = value.charAt(i);
        if (!escaping) {
            if (ch == '\\') {
                escaping = true;
            } else {
                builder.append(ch);
            }
            continue;
        }

        switch (ch) {
            case '"':
                builder.append('"');
                break;
            case '\\':
                builder.append('\\');
                break;
            case '/':
                builder.append('/');
                break;
            case 'b':
                builder.append('\b');
                break;
            case 'f':
                builder.append('\f');
                break;
            case 'n':
                builder.append('\n');
                break;
            case 'r':
                builder.append('\r');
                break;
            case 't':
                builder.append('\t');
                break;
            case 'u':
                if (i + 4 < value.length()) {
                    String hex = value.substring(i + 1, i + 5);
                    try {
                        builder.append((char) Integer.parseInt(hex, 16));
                        i += 4;
                    } catch (NumberFormatException ex) {
                        builder.append("\\u").append(hex);
                        i += 4;
                    }
                } else {
                    builder.append("\\u");
                }
                break;
            default:
                builder.append(ch);
                break;
        }
        escaping = false;
    }

    if (escaping) {
        builder.append('\\');
    }

    return builder.toString();
}

private String readStream(InputStream stream) throws IOException {
    if (stream == null) {
        return "";
    }

    ByteArrayOutputStream output = new ByteArrayOutputStream();
    byte[] buffer = new byte[4096];
    int length;

    while ((length = stream.read(buffer)) != -1) {
        output.write(buffer, 0, length);
    }

    return output.toString(StandardCharsets.UTF_8.name());
}

private String abbreviate(String value, int maxLength) {
    if (value == null) {
        return "";
    }
    if (value.length() <= maxLength) {
        return value;
    }
    return value.substring(0, maxLength) + "...";
}

private String extractByPattern(String source, String regex) {
    Matcher matcher = Pattern.compile(regex, Pattern.DOTALL).matcher(source);
    if (matcher.find()) {
        return unescapeJson(matcher.group(1));
    }
    return null;
}

private String extractAssistantMessage(String responseBody) throws IOException {
    String[] patterns = new String[] {
        "\"message\"\\s*:\\s*\\{.*?\"content\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"",
        "\"content\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"",
        "\"output_text\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"",
        "\"text\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\""
    };

    for (int i = 0; i < patterns.length; i++) {
        String content = extractByPattern(responseBody, patterns[i]);
        if (content != null && content.trim().length() > 0) {
            return content;
        }
    }

    throw new IOException("未能解析模型返回内容：" + abbreviate(responseBody, 240));
}

private String extractErrorMessage(String responseBody) {
    String message = extractByPattern(responseBody, "\"message\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"");
    if (message != null && message.trim().length() > 0) {
        return message;
    }
    return abbreviate(responseBody, 240);
}

private String flagValue(String value) {
    return value != null && value.trim().length() > 0 ? "已设置" : "未设置";
}

private String buildDiagnosticMessage(String prefix, Exception ex) {
    String reason = ex == null || ex.getMessage() == null || ex.getMessage().trim().length() == 0
        ? "未知错误"
        : ex.getMessage().trim();

    return prefix
        + "；原因：" + reason
        + "；模型：" + API_MODEL
        + "；接口：" + API_ENDPOINT
        + "；Project 头：" + flagValue(API_PROJECT)
        + "；Organization 头：" + flagValue(API_ORGANIZATION);
}

private String extractStreamingDelta(String responseBody) {
    return extractByPattern(responseBody, "\"delta\"\\s*:\\s*\\{.*?\"content\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"");
}

private String buildScopedKey(String baseKey, boolean isLoggedIn) {
    return isLoggedIn ? baseKey : baseKey + "Guest";
}

private boolean isStopRequested(HttpSession session, String requestId, String stopRequestKey) {
    Object stopRequestId = session.getAttribute(stopRequestKey);
    return requestId != null && requestId.equals(stopRequestId);
}

private void clearRequestState(HttpSession session, String requestId, String activeRequestKey, String stopRequestKey) {
    Object activeRequestId = session.getAttribute(activeRequestKey);
    if (requestId != null && requestId.equals(activeRequestId)) {
        session.removeAttribute(activeRequestKey);
    }

    Object stopRequestId = session.getAttribute(stopRequestKey);
    if (requestId != null && requestId.equals(stopRequestId)) {
        session.removeAttribute(stopRequestKey);
    }
}

private String buildRequestBody(List<Map<String, String>> history) {
    StringBuilder builder = new StringBuilder();
    builder.append("{");
    builder.append("\"model\":\"").append(jsonEscape(API_MODEL)).append("\",");
    builder.append("\"messages\":[");
    builder.append("{\"role\":\"system\",\"content\":\"").append(jsonEscape(SYSTEM_PROMPT)).append("\"}");

    int start = Math.max(0, history.size() - MAX_HISTORY_MESSAGES);
    for (int i = start; i < history.size(); i++) {
        Map<String, String> item = history.get(i);
        String role = item.get("role");
        String content = item.get("content");

        if (role == null || content == null || content.trim().length() == 0) {
            continue;
        }

        builder.append(",{\"role\":\"")
            .append(jsonEscape(role))
            .append("\",\"content\":\"")
            .append(jsonEscape(content))
            .append("\"}");
    }

    builder.append("],\"temperature\":0.7,\"stream\":true}");
    return builder.toString();
}

private ModelResult callModel(
    List<Map<String, String>> history,
    HttpSession session,
    String requestId,
    String activeRequestKey,
    String stopRequestKey
) throws IOException {
    HttpURLConnection connection = (HttpURLConnection) new URL(API_ENDPOINT).openConnection();
    connection.setRequestMethod("POST");
    connection.setConnectTimeout(15000);
    connection.setReadTimeout(60000);
    connection.setDoOutput(true);
    connection.setRequestProperty("Content-Type", "application/json; charset=UTF-8");
    connection.setRequestProperty("Accept", "text/event-stream");
    connection.setRequestProperty("Authorization", "Bearer " + API_KEY);
    if (API_PROJECT != null && API_PROJECT.trim().length() > 0) {
        connection.setRequestProperty("OpenAI-Project", API_PROJECT.trim());
    }
    if (API_ORGANIZATION != null && API_ORGANIZATION.trim().length() > 0) {
        connection.setRequestProperty("OpenAI-Organization", API_ORGANIZATION.trim());
    }

    String requestBody = buildRequestBody(history);
    OutputStream outputStream = null;
    InputStream inputStream = null;
    BufferedReader reader = null;
    StringBuilder assistantReply = new StringBuilder();
    StringBuilder rawResponse = new StringBuilder();
    boolean stopped = false;
    boolean sawStreamPayload = false;

    try {
        outputStream = connection.getOutputStream();
        outputStream.write(requestBody.getBytes(StandardCharsets.UTF_8));
        outputStream.flush();

        int statusCode = connection.getResponseCode();
        inputStream = statusCode >= 200 && statusCode < 300
            ? connection.getInputStream()
            : connection.getErrorStream();

        if (statusCode < 200 || statusCode >= 300) {
            String responseBody = readStream(inputStream);
            throw new IOException("模型接口调用失败（HTTP " + statusCode + "）：" + extractErrorMessage(responseBody));
        }

        reader = new BufferedReader(new InputStreamReader(inputStream, StandardCharsets.UTF_8));
        String line;
        while ((line = reader.readLine()) != null) {
            rawResponse.append(line).append('\n');

            if (isStopRequested(session, requestId, stopRequestKey)) {
                stopped = true;
                break;
            }

            if (!line.startsWith("data:")) {
                continue;
            }

            String data = line.substring(5).trim();
            if (data.length() == 0) {
                continue;
            }

            if ("[DONE]".equals(data)) {
                break;
            }

            sawStreamPayload = true;
            String delta = extractStreamingDelta(data);
            if (delta != null && delta.length() > 0) {
                assistantReply.append(delta);
            }
        }

        if (!stopped && assistantReply.length() == 0) {
            String responseText = rawResponse.toString().trim();
            if (responseText.length() > 0 && !sawStreamPayload) {
                assistantReply.append(extractAssistantMessage(responseText));
            }
        }

        ModelResult result = new ModelResult();
        result.reply = assistantReply.toString();
        result.stopped = stopped || isStopRequested(session, requestId, stopRequestKey);
        return result;
    } finally {
        if (reader != null) {
            reader.close();
        }
        if (inputStream != null) {
            inputStream.close();
        }
        if (outputStream != null) {
            outputStream.close();
        }
        connection.disconnect();
        clearRequestState(session, requestId, activeRequestKey, stopRequestKey);
    }
}
%>
<%
request.setCharacterEncoding("UTF-8");

boolean isLoggedIn = Boolean.TRUE.equals(session.getAttribute("loggedIn"));
String username = isLoggedIn ? String.valueOf(session.getAttribute("username")) : "\u8bbf\u5ba2\u6a21\u5f0f";
String chatSubtitle = isLoggedIn ? username : "\u8bbf\u5ba2\u6a21\u5f0f \u00b7 \u65e0\u9700\u767b\u5f55";
String backHref = isLoggedIn ? "dashboard.jsp" : "index.jsp";
String backLabel = isLoggedIn ? "\u8fd4\u56de\u5de5\u4f5c\u53f0" : "\u8fd4\u56de\u9996\u9875";
String chatSessionKey = buildScopedKey(CHAT_SESSION_KEY, isLoggedIn);
String activeRequestKey = buildScopedKey(CHAT_ACTIVE_REQUEST_KEY, isLoggedIn);
String stopRequestKey = buildScopedKey(CHAT_STOP_REQUEST_KEY, isLoggedIn);

List<Map<String, String>> chatHistory = (List<Map<String, String>>) session.getAttribute(chatSessionKey);
if (chatHistory == null) {
    chatHistory = new ArrayList<Map<String, String>>();
    session.setAttribute(chatSessionKey, chatHistory);
}

if ("POST".equalsIgnoreCase(request.getMethod())) {
    response.setContentType("application/json; charset=UTF-8");
    String action = request.getParameter("action");

    if ("stop".equals(action)) {
        Object activeRequestId = session.getAttribute(activeRequestKey);
        if (activeRequestId != null) {
            session.setAttribute(stopRequestKey, String.valueOf(activeRequestId));
        }
        response.getWriter().write("{\"success\":true,\"message\":\"已请求终止生成。\"}");
        return;
    }

    if ("clear".equals(action)) {
        session.removeAttribute(chatSessionKey);
        session.removeAttribute(activeRequestKey);
        session.removeAttribute(stopRequestKey);
        response.getWriter().write("{\"success\":true,\"message\":\"聊天记录已清空。\"}");
        return;
    }

    if ("send".equals(action)) {
        String message = request.getParameter("message") == null ? "" : request.getParameter("message").trim();
        if (message.length() == 0) {
            response.setStatus(400);
            response.getWriter().write("{\"success\":false,\"message\":\"请输入消息后再发送。\"}");
            return;
        }

        try {
            String requestId = UUID.randomUUID().toString();
            session.setAttribute(activeRequestKey, requestId);
            session.removeAttribute(stopRequestKey);

            chatHistory.add(createMessage("user", message));
            trimHistory(chatHistory);
            ModelResult result = callModel(chatHistory, session, requestId, activeRequestKey, stopRequestKey);
            String assistantReply = result.reply == null ? "" : result.reply.trim();

            if (!result.stopped && assistantReply.length() == 0) {
                throw new IOException("模型没有返回可显示的回复，请检查 API Key、模型权限或接口地址。");
            }

            if (assistantReply.length() > 0) {
                chatHistory.add(createMessage("assistant", assistantReply));
                trimHistory(chatHistory);
            }

            session.setAttribute(chatSessionKey, chatHistory);

            response.getWriter().write(
                "{\"success\":true,\"userMessage\":\"" + jsonEscape(message)
                    + "\",\"assistantMessage\":\"" + jsonEscape(assistantReply)
                    + "\",\"stopped\":" + result.stopped + "}"
            );
        } catch (Exception ex) {
            response.setStatus(502);
            String diagnosticMessage = buildDiagnosticMessage("消息发送失败", ex);
            response.getWriter().write(
                "{\"success\":false,\"message\":\"" + jsonEscape(diagnosticMessage) + "\"}"
            );
        }
        return;
    }

    response.setStatus(400);
    response.getWriter().write("{\"success\":false,\"message\":\"无效请求。\"}");
    return;
}
%>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>心灵疗愈 | 聊天</title>
    <link rel="stylesheet" href="assets/css/site.css">
    <style>
        .chat-page {
            min-height: 100vh;
            padding: 24px 0;
            background:
                radial-gradient(circle at top left, rgba(216, 138, 69, 0.14), transparent 24%),
                radial-gradient(circle at top right, rgba(46, 125, 114, 0.14), transparent 22%),
                linear-gradient(180deg, #f4efe6 0%, #eef3f7 52%, #f8fbfc 100%);
        }

        .chat-frame {
            width: min(1120px, calc(100% - 40px));
            margin: 0 auto;
        }

        .chat-shell {
            height: calc(100vh - 48px);
            min-height: 720px;
            display: grid;
            grid-template-rows: auto 1fr auto;
            overflow: hidden;
            background: rgba(255, 255, 255, 0.92);
            border: 1px solid rgba(23, 48, 66, 0.08);
            border-radius: 34px;
            box-shadow: 0 24px 60px rgba(18, 38, 58, 0.12);
            backdrop-filter: blur(18px);
        }

        .chat-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            padding: 22px 24px;
            border-bottom: 1px solid rgba(23, 48, 66, 0.08);
            background: rgba(255, 255, 255, 0.9);
        }

        .chat-title {
            display: flex;
            align-items: center;
            gap: 12px;
            min-width: 0;
        }

        .chat-title-mark {
            width: 44px;
            height: 44px;
            border-radius: 16px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            background: linear-gradient(135deg, var(--primary), var(--secondary));
            color: #fff;
            font-weight: 700;
            box-shadow: 0 10px 24px rgba(46, 125, 114, 0.18);
        }

        .chat-title-copy {
            min-width: 0;
        }

        .chat-title-copy h1 {
            margin: 0;
            font-size: 1.22rem;
        }

        .chat-title-copy span {
            display: block;
            margin-top: 4px;
            color: var(--muted);
            font-size: 0.94rem;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }

        .chat-toolbar {
            display: flex;
            align-items: center;
            gap: 10px;
            flex-wrap: wrap;
        }

        .chat-tool {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 42px;
            padding: 0 16px;
            border-radius: 999px;
            border: 1px solid rgba(23, 48, 66, 0.1);
            background: rgba(255, 255, 255, 0.82);
            color: var(--text);
            cursor: pointer;
            transition: transform 0.18s ease, background 0.18s ease, border-color 0.18s ease;
        }

        .chat-tool:hover {
            transform: translateY(-1px);
            background: rgba(255, 255, 255, 1);
        }

        .chat-tool-danger {
            color: #b42318;
        }

        .chat-history {
            overflow-y: auto;
            padding: 26px 24px 12px;
            background:
                radial-gradient(circle at 12% 18%, rgba(255, 255, 255, 0.68), transparent 18%),
                linear-gradient(180deg, rgba(244, 239, 230, 0.52), rgba(238, 243, 247, 0.62));
            scroll-behavior: smooth;
        }

        .chat-history::-webkit-scrollbar {
            width: 10px;
        }

        .chat-history::-webkit-scrollbar-thumb {
            background: rgba(23, 48, 66, 0.16);
            border-radius: 999px;
            border: 2px solid transparent;
            background-clip: padding-box;
        }

        .chat-history::-webkit-scrollbar-track {
            background: transparent;
        }

        .chat-messages {
            display: flex;
            flex-direction: column;
            gap: 14px;
        }

        .chat-empty {
            width: fit-content;
            max-width: 100%;
            margin: 16vh auto 0;
            padding: 12px 18px;
            border-radius: 999px;
            background: rgba(255, 255, 255, 0.82);
            border: 1px solid rgba(23, 48, 66, 0.08);
            color: var(--muted);
            font-size: 0.95rem;
        }

        .chat-row {
            display: flex;
            align-items: flex-end;
            gap: 10px;
            width: 100%;
        }

        .chat-row-assistant {
            justify-content: flex-start;
        }

        .chat-row-user {
            justify-content: flex-end;
        }

        .chat-row-user .chat-avatar {
            order: 2;
        }

        .chat-row-user .chat-bubble {
            order: 1;
        }

        .chat-avatar {
            width: 38px;
            height: 38px;
            flex: 0 0 38px;
            border-radius: 14px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            font-size: 0.9rem;
            font-weight: 700;
            color: #fff;
            box-shadow: 0 8px 18px rgba(18, 38, 58, 0.12);
        }

        .chat-avatar-ai {
            background: linear-gradient(135deg, #5d7df6, #2e7d72);
        }

        .chat-avatar-user {
            background: linear-gradient(135deg, #d88a45, #c56a2c);
        }

        .chat-bubble {
            position: relative;
            max-width: min(760px, 78%);
            padding: 14px 16px;
            border-radius: 22px;
            box-shadow: 0 12px 28px rgba(18, 38, 58, 0.08);
            white-space: pre-wrap;
            word-break: break-word;
            line-height: 1.75;
            transform-origin: bottom;
        }

        .chat-bubble::after {
            content: "";
            position: absolute;
            bottom: 10px;
            width: 14px;
            height: 14px;
            transform: rotate(45deg);
        }

        .chat-bubble-assistant {
            background: rgba(255, 255, 255, 0.96);
            border: 1px solid rgba(23, 48, 66, 0.08);
            color: var(--text);
            border-bottom-left-radius: 8px;
        }

        .chat-bubble-assistant::after {
            left: -6px;
            background: rgba(255, 255, 255, 0.96);
            border-left: 1px solid rgba(23, 48, 66, 0.08);
            border-bottom: 1px solid rgba(23, 48, 66, 0.08);
        }

        .chat-bubble-user {
            background: linear-gradient(135deg, rgba(46, 125, 114, 0.98), rgba(31, 95, 87, 0.94));
            color: #fff;
            border-bottom-right-radius: 8px;
        }

        .chat-bubble-user::after {
            right: -6px;
            background: rgba(31, 95, 87, 0.96);
        }

        .chat-bubble-error {
            background: rgba(180, 35, 24, 0.1);
            border: 1px solid rgba(180, 35, 24, 0.16);
            color: #8f1f16;
        }

        .chat-bubble-error::after {
            left: -6px;
            background: rgba(180, 35, 24, 0.1);
            border-left: 1px solid rgba(180, 35, 24, 0.16);
            border-bottom: 1px solid rgba(180, 35, 24, 0.16);
        }

        .message-enter-assistant {
            animation: bubbleInLeft 0.28s cubic-bezier(.2, .75, .2, 1);
        }

        .message-enter-user {
            animation: bubbleInRight 0.28s cubic-bezier(.2, .75, .2, 1);
        }

        .chat-typing {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            min-width: 54px;
            min-height: 18px;
        }

        .chat-typing span {
            width: 8px;
            height: 8px;
            border-radius: 50%;
            background: rgba(23, 48, 66, 0.35);
            animation: typingBounce 0.9s infinite ease-in-out;
        }

        .chat-typing span:nth-child(2) {
            animation-delay: 0.12s;
        }

        .chat-typing span:nth-child(3) {
            animation-delay: 0.24s;
        }

        .chat-composer {
            padding: 16px 18px 18px;
            border-top: 1px solid rgba(23, 48, 66, 0.08);
            background: rgba(255, 255, 255, 0.94);
        }

        .chat-input-wrap {
            display: grid;
            grid-template-columns: 1fr auto;
            gap: 12px;
            align-items: end;
            padding: 12px;
            border-radius: 24px;
            background: rgba(247, 249, 251, 0.98);
            border: 1px solid rgba(23, 48, 66, 0.08);
        }

        .chat-input {
            width: 100%;
            min-height: 52px;
            max-height: 180px;
            border: none;
            resize: none;
            padding: 4px 8px;
            background: transparent;
            outline: none;
            color: var(--text);
            line-height: 1.7;
        }

        .chat-send {
            min-width: 104px;
            min-height: 52px;
            padding: 0 20px;
            border: none;
            border-radius: 18px;
            background: linear-gradient(135deg, var(--primary), var(--primary-dark));
            color: #fff;
            font-weight: 700;
            cursor: pointer;
            box-shadow: 0 10px 24px rgba(46, 125, 114, 0.22);
            transition: transform 0.18s ease, box-shadow 0.18s ease, opacity 0.18s ease;
        }

        .chat-send:hover {
            transform: translateY(-1px);
            box-shadow: 0 14px 28px rgba(46, 125, 114, 0.24);
        }

        .chat-send.chat-send-stop {
            background: linear-gradient(135deg, #c9473a, #a92b20);
            box-shadow: 0 10px 24px rgba(180, 35, 24, 0.22);
        }

        .chat-send.chat-send-stop:hover {
            box-shadow: 0 14px 28px rgba(180, 35, 24, 0.26);
        }

        .chat-send:disabled,
        .chat-tool:disabled {
            opacity: 0.6;
            cursor: not-allowed;
            transform: none;
            box-shadow: none;
        }

        .chat-status {
            min-height: 20px;
            margin-top: 8px;
            padding-left: 6px;
            color: var(--muted);
            font-size: 0.92rem;
        }

        .chat-status.is-error {
            color: #b42318;
        }

        .chat-status.is-success {
            color: #1e8b5a;
        }

        @keyframes bubbleInLeft {
            from {
                opacity: 0;
                transform: translate3d(-20px, 10px, 0) scale(0.96);
            }
            to {
                opacity: 1;
                transform: translate3d(0, 0, 0) scale(1);
            }
        }

        @keyframes bubbleInRight {
            from {
                opacity: 0;
                transform: translate3d(20px, 10px, 0) scale(0.96);
            }
            to {
                opacity: 1;
                transform: translate3d(0, 0, 0) scale(1);
            }
        }

        @keyframes typingBounce {
            0%, 80%, 100% {
                transform: translateY(0);
                opacity: 0.45;
            }
            40% {
                transform: translateY(-4px);
                opacity: 1;
            }
        }

        @media (max-width: 860px) {
            .chat-frame {
                width: min(1120px, calc(100% - 24px));
            }

            .chat-shell {
                height: calc(100vh - 24px);
                min-height: 0;
                border-radius: 26px;
            }

            .chat-header {
                padding: 18px 16px;
            }

            .chat-history {
                padding: 18px 14px 10px;
            }

            .chat-composer {
                padding: 12px;
            }
        }

        @media (max-width: 640px) {
            .chat-header {
                align-items: flex-start;
                flex-direction: column;
            }

            .chat-toolbar {
                width: 100%;
            }

            .chat-tool,
            .chat-send {
                flex: 1;
            }

            .chat-input-wrap {
                grid-template-columns: 1fr;
            }

            .chat-bubble {
                max-width: calc(100% - 52px);
            }
        }
    </style>
</head>
<body class="chat-page">
    <div class="chat-frame">
        <main class="chat-shell">
            <header class="chat-header">
                <div class="chat-title">
                    <div class="chat-title-mark">AI</div>
                    <div class="chat-title-copy">
                        <h1>聊天</h1>
                        <span><%= escapeHtml(chatSubtitle) %></span>
                    </div>
                </div>
                <div class="chat-toolbar">
                    <a class="chat-tool" href="<%= backHref %>"><%= backLabel %></a>
                    <button class="chat-tool chat-tool-danger" type="button" data-chat-clear>清空记录</button>
                </div>
            </header>

            <section class="chat-history" data-chat-history>
                <div class="chat-empty" data-chat-empty <%= chatHistory.isEmpty() ? "" : "hidden" %>>开始聊天</div>
                <div class="chat-messages" data-chat-messages>
                    <% for (int i = 0; i < chatHistory.size(); i++) {
                        Map<String, String> item = chatHistory.get(i);
                        String role = item.get("role");
                        String content = item.get("content");
                        boolean isUser = "user".equals(role);
                    %>
                    <div class="chat-row <%= isUser ? "chat-row-user" : "chat-row-assistant" %>">
                        <div class="chat-avatar <%= isUser ? "chat-avatar-user" : "chat-avatar-ai" %>"><%= isUser ? "我" : "BLZ" %></div>
                        <article class="chat-bubble <%= isUser ? "chat-bubble-user" : "chat-bubble-assistant" %>">
                            <div class="chat-content"><%= escapeHtml(content) %></div>
                        </article>
                    </div>
                    <% } %>
                </div>
            </section>

            <form class="chat-composer" data-chat-form>
                <div class="chat-input-wrap">
                    <textarea class="chat-input" data-chat-input placeholder="输入消息，Enter 发送，Shift + Enter 换行"></textarea>
                    <button class="chat-send" type="button" data-chat-send>发送</button>
                </div>
                <div class="chat-status" data-chat-status aria-live="polite"></div>
            </form>
        </main>
    </div>

    <script>
        document.addEventListener("DOMContentLoaded", function () {
            var historyEl = document.querySelector("[data-chat-history]");
            var messagesEl = document.querySelector("[data-chat-messages]");
            var emptyEl = document.querySelector("[data-chat-empty]");
            var formEl = document.querySelector("[data-chat-form]");
            var inputEl = document.querySelector("[data-chat-input]");
            var statusEl = document.querySelector("[data-chat-status]");
            var sendButton = document.querySelector("[data-chat-send]");
            var clearButton = document.querySelector("[data-chat-clear]");
            var isSending = false;
            var isStopping = false;
            var statusTimer = null;

            function setStatus(text, type) {
                window.clearTimeout(statusTimer);
                statusEl.textContent = text || "";
                statusEl.className = "chat-status";

                if (type === "error") {
                    statusEl.classList.add("is-error");
                    return;
                }

                if (type === "success") {
                    statusEl.classList.add("is-success");
                }

                if (text) {
                    statusTimer = window.setTimeout(function () {
                        statusEl.textContent = "";
                        statusEl.className = "chat-status";
                    }, 2200);
                }
            }

            function syncSendButton() {
                sendButton.textContent = isSending ? (isStopping ? "终止中" : "终止") : "发送";
                sendButton.classList.toggle("chat-send-stop", isSending);
                sendButton.disabled = isStopping;
            }

            function setBusy(isBusy) {
                isSending = isBusy;
                if (!isBusy) {
                    isStopping = false;
                }
                clearButton.disabled = isBusy;
                syncSendButton();
            }

            function updateEmptyState() {
                emptyEl.hidden = messagesEl.children.length > 0;
            }

            function scrollToBottom() {
                historyEl.scrollTop = historyEl.scrollHeight;
            }

            function autoResize() {
                inputEl.style.height = "52px";
                inputEl.style.height = Math.min(inputEl.scrollHeight, 180) + "px";
            }

            function createAvatar(role) {
                var avatar = document.createElement("div");
                avatar.className = "chat-avatar " + (role === "user" ? "chat-avatar-user" : "chat-avatar-ai");
                avatar.textContent = role === "user" ? "我" : "BLZ";
                return avatar;
            }

            function createBubbleRow(role, content, extraBubbleClass) {
                var row = document.createElement("div");
                row.className = "chat-row " + (role === "user" ? "chat-row-user" : "chat-row-assistant");

                var bubble = document.createElement("article");
                bubble.className = "chat-bubble "
                    + (role === "user" ? "chat-bubble-user message-enter-user" : "chat-bubble-assistant message-enter-assistant");

                if (extraBubbleClass) {
                    bubble.className += " " + extraBubbleClass;
                }

                var contentEl = document.createElement("div");
                contentEl.className = "chat-content";
                contentEl.textContent = content;

                bubble.appendChild(contentEl);
                row.appendChild(createAvatar(role));
                row.appendChild(bubble);
                return row;
            }

            function createTypingRow() {
                var row = document.createElement("div");
                row.className = "chat-row chat-row-assistant";
                row.setAttribute("data-typing-row", "true");

                var bubble = document.createElement("article");
                bubble.className = "chat-bubble chat-bubble-assistant message-enter-assistant";

                var typing = document.createElement("div");
                typing.className = "chat-typing";
                typing.innerHTML = "<span></span><span></span><span></span>";

                bubble.appendChild(typing);
                row.appendChild(createAvatar("assistant"));
                row.appendChild(bubble);
                return row;
            }

            async function readJson(response) {
                var text = await response.text();
                try {
                    return JSON.parse(text);
                } catch (error) {
                    throw new Error(text || "服务器返回内容无法解析。");
                }
            }

            async function sendMessage() {
                if (isSending) {
                    return;
                }

                var message = inputEl.value.trim();
                if (!message) {
                    inputEl.focus();
                    setStatus("请输入消息后再发送。", "error");
                    return;
                }

                var userRow = createBubbleRow("user", message, "");
                var typingRow = createTypingRow();

                messagesEl.appendChild(userRow);
                messagesEl.appendChild(typingRow);
                inputEl.value = "";
                autoResize();
                updateEmptyState();
                scrollToBottom();
                setBusy(true);
                setStatus("", "");

                try {
                    var response = await fetch("chat.jsp", {
                        method: "POST",
                        headers: {
                            "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
                            "X-Requested-With": "XMLHttpRequest"
                        },
                        body: new URLSearchParams({
                            action: "send",
                            message: message
                        }).toString()
                    });

                    var data = await readJson(response);
                    if (!response.ok || !data.success) {
                        throw new Error(data.message || "发送失败，请稍后重试。");
                    }

                    typingRow.remove();
                    if (data.assistantMessage) {
                        messagesEl.appendChild(createBubbleRow("assistant", data.assistantMessage, ""));
                    }
                    scrollToBottom();
                    if (data.stopped) {
                        setStatus("已终止生成。", "success");
                    }
                    inputEl.focus();
                } catch (error) {
                    typingRow.remove();
                    var detailedMessage = error.message || "发送失败，请检查模型接口配置。";
                    messagesEl.appendChild(
                        createBubbleRow("assistant", detailedMessage, "chat-bubble-error")
                    );
                    scrollToBottom();
                    setStatus(detailedMessage, "error");
                } finally {
                    setBusy(false);
                }
            }

            async function stopGeneration() {
                if (!isSending || isStopping) {
                    return;
                }

                isStopping = true;
                syncSendButton();
                setStatus("正在终止生成...", "success");

                try {
                    var response = await fetch("chat.jsp", {
                        method: "POST",
                        headers: {
                            "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
                            "X-Requested-With": "XMLHttpRequest"
                        },
                        body: new URLSearchParams({
                            action: "stop"
                        }).toString()
                    });

                    var data = await readJson(response);
                    if (!response.ok || !data.success) {
                        throw new Error(data.message || "终止失败，请稍后重试。");
                    }
                } catch (error) {
                    isStopping = false;
                    syncSendButton();
                    setStatus(error.message || "终止失败，请稍后重试。", "error");
                }
            }

            async function clearHistory() {
                if (isSending) {
                    return;
                }

                setBusy(true);

                try {
                    var response = await fetch("chat.jsp", {
                        method: "POST",
                        headers: {
                            "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8",
                            "X-Requested-With": "XMLHttpRequest"
                        },
                        body: new URLSearchParams({
                            action: "clear"
                        }).toString()
                    });

                    var data = await readJson(response);
                    if (!response.ok || !data.success) {
                        throw new Error(data.message || "清空失败，请稍后重试。");
                    }

                    messagesEl.innerHTML = "";
                    updateEmptyState();
                    setStatus("聊天记录已清空。", "success");
                    inputEl.focus();
                } catch (error) {
                    setStatus(error.message || "清空失败，请稍后重试。", "error");
                } finally {
                    setBusy(false);
                }
            }

            formEl.addEventListener("submit", function (event) {
                event.preventDefault();
                if (!isSending) {
                    sendMessage();
                }
            });

            inputEl.addEventListener("input", autoResize);

            inputEl.addEventListener("keydown", function (event) {
                if (event.key === "Enter" && !event.shiftKey) {
                    event.preventDefault();
                    if (!isSending) {
                        sendMessage();
                    }
                }
            });

            sendButton.addEventListener("click", function () {
                if (isSending) {
                    stopGeneration();
                    return;
                }
                sendMessage();
            });

            clearButton.addEventListener("click", clearHistory);

            autoResize();
            updateEmptyState();
            syncSendButton();
            scrollToBottom();
        });
    </script>
</body>
</html>
