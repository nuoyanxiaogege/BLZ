<%
String contactSuccessView = (String) request.getAttribute("contactSuccess");
String nameValueView = (String) request.getAttribute("nameValue");
String emailValueView = (String) request.getAttribute("emailValue");
String messageValueView = (String) request.getAttribute("messageValue");
%>
<main>
    <section class="page-hero">
        <div class="container">
            <div class="page-hero-card compact">
                <div class="section-label">Contact Us</div>
                <h1>&#32852;&#31995;&#25105;&#20204;</h1>
                <p>&#22914;&#26524;&#20320;&#24819;&#20102;&#35299;&#24179;&#21488;&#21512;&#20316;&#12289;&#20135;&#21697;&#20307;&#39564;&#25110;&#20869;&#23481;&#20849;&#24314;&#65292;&#21487;&#20197;&#20174;&#36825;&#37324;&#24320;&#22987;&#12290;</p>
            </div>
        </div>
    </section>

    <section class="section">
        <div class="container contact-grid">
            <article class="contact-card">
                <span class="card-tag">&#20135;&#21697;&#21672;&#35810;</span>
                <h3>&#36866;&#21512;&#24819;&#20102;&#35299;&#24179;&#21488;&#30340;&#20154;</h3>
                <p>&#21487;&#20197;&#30041;&#35328;&#20102;&#35299;&#21151;&#33021;&#26041;&#21521;&#12289;&#35797;&#29992;&#26041;&#24335;&#21644;&#21518;&#32493;&#26356;&#26032;&#35745;&#21010;&#12290;</p>
            </article>
            <article class="contact-card">
                <span class="card-tag">&#21512;&#20316;&#27807;&#36890;</span>
                <h3>&#36866;&#21512;&#23398;&#26657;&#12289;&#26426;&#26500;&#21644;&#20225;&#19994;</h3>
                <p>&#21487;&#29992;&#20110;&#35838;&#31243;&#21512;&#20316;&#12289;&#21592;&#24037;&#20851;&#24576;&#12289;&#24515;&#29702;&#25903;&#25345;&#39033;&#30446;&#23637;&#31034;&#25110;&#32852;&#21512;&#27963;&#21160;&#27807;&#36890;&#12290;</p>
            </article>
        </div>
    </section>

    <section class="section">
        <div class="container grid-2">
            <article class="panel-card">
                <div class="section-label">&#32852;&#31995;&#26041;&#24335;</div>
                <h2>&#32852;&#31995;&#20449;&#24687;</h2>
                <ul class="support-list">
                    <li>&#37038;&#31665;&#65306;support@xinqing-demo.local</li>
                    <li>&#26102;&#38388;&#65306;&#21608;&#19968;&#33267;&#21608;&#20116; 10:00 - 18:00</li>
                    <li>&#26041;&#21521;&#65306;&#20135;&#21697;&#21672;&#35810;&#12289;&#21512;&#20316;&#27807;&#36890;&#12289;&#20869;&#23481;&#21453;&#39304;</li>
                </ul>
            </article>

            <article class="panel-card">
                <div class="section-label">&#22312;&#32447;&#30041;&#35328;</div>
                <h2>&#32473;&#25105;&#20204;&#20889;&#19968;&#26465;&#28040;&#24687;</h2>
                <% if (contactSuccessView != null) { %>
                <div class="message-box success"><%= contactSuccessView %></div>
                <% } %>
                <form method="post" action="contact.jsp" class="form-stack">
                    <label class="field">
                        <span>&#22995;&#21517;</span>
                        <input type="text" name="name" value="<%= nameValueView == null ? "" : nameValueView %>" placeholder="&#35831;&#36755;&#20837;&#22995;&#21517;" required>
                    </label>
                    <label class="field">
                        <span>&#37038;&#31665;</span>
                        <input type="email" name="email" value="<%= emailValueView == null ? "" : emailValueView %>" placeholder="&#35831;&#36755;&#20837;&#37038;&#31665;" required>
                    </label>
                    <label class="field">
                        <span>&#20869;&#23481;</span>
                        <textarea name="message" placeholder="&#35831;&#36755;&#20837;&#20320;&#30340;&#38382;&#39064;&#25110;&#24819;&#27861;" required><%= messageValueView == null ? "" : messageValueView %></textarea>
                    </label>
                    <button class="btn btn-primary" type="submit">&#25552;&#20132;&#30041;&#35328;</button>
                </form>
            </article>
        </div>
    </section>
</main>
