document.addEventListener("DOMContentLoaded", () => {
    if ((document.body.dataset.page || "") !== "psych-test") {
        return;
    }

    const apiUrl = "api/workspace-data.jsp";
    const questionCount = 20;
    const questions = [
        { id: 1, text: "\u6211\u89c9\u5f97\u95f7\u95f7\u4e0d\u4e50\uff0c\u60c5\u7eea\u4f4e\u6c89\u3002" },
        { id: 2, text: "\u6211\u89c9\u5f97\u4e00\u5929\u4e4b\u4e2d\u65e9\u6668\u6700\u597d\u3002" },
        { id: 3, text: "\u6211\u4e00\u9635\u9635\u60f3\u54ed\u51fa\u6765\u6216\u89c9\u5f97\u60f3\u54ed\u3002" },
        { id: 4, text: "\u6211\u665a\u4e0a\u7761\u7720\u4e0d\u597d\u3002" },
        { id: 5, text: "\u6211\u5403\u5f97\u8ddf\u5e73\u5e38\u4e00\u6837\u591a\u3002" },
        { id: 6, text: "\u6211\u7684\u6027\u529f\u80fd\u6b63\u5e38\u3002" },
        { id: 7, text: "\u6211\u89c9\u5f97\u4f53\u91cd\u51cf\u8f7b\u3002" },
        { id: 8, text: "\u6211\u4e3a\u4fbf\u79d8\u70e6\u607c\u3002" },
        { id: 9, text: "\u6211\u7684\u5fc3\u8df3\u6bd4\u5e73\u65f6\u5feb\u3002" },
        { id: 10, text: "\u6211\u65e0\u7f18\u65e0\u6545\u5730\u611f\u5230\u75b2\u4e4f\u3002" },
        { id: 11, text: "\u6211\u7684\u5934\u8111\u8ddf\u5e73\u5e38\u4e00\u6837\u6e05\u695a\u3002" },
        { id: 12, text: "\u6211\u89c9\u5f97\u7ecf\u5e38\u505a\u7684\u4e8b\u60c5\u5e76\u6ca1\u6709\u56f0\u96be\u3002" },
        { id: 13, text: "\u6211\u89c9\u5f97\u4e0d\u5b89\u800c\u5e73\u9759\u4e0d\u4e0b\u6765\u3002" },
        { id: 14, text: "\u6211\u5bf9\u5c06\u6765\u62b1\u6709\u5e0c\u671b\u3002" },
        { id: 15, text: "\u6211\u6bd4\u5e73\u5e38\u5bb9\u6613\u751f\u6c14\u6fc0\u52a8\u3002" },
        { id: 16, text: "\u6211\u89c9\u5f97\u505a\u51fa\u51b3\u5b9a\u662f\u5bb9\u6613\u7684\u3002" },
        { id: 17, text: "\u6211\u89c9\u5f97\u81ea\u5df1\u662f\u6709\u7528\u548c\u4e0d\u53ef\u7f3a\u5c11\u7684\u4eba\u3002" },
        { id: 18, text: "\u6211\u7684\u751f\u6d3b\u5f88\u6709\u610f\u601d\u3002" },
        { id: 19, text: "\u5047\u82e5\u6211\u6b7b\u4e86\uff0c\u522b\u4eba\u4f1a\u8fc7\u5f97\u66f4\u597d\u3002" },
        { id: 20, text: "\u5e73\u5e38\u611f\u5174\u8da3\u7684\u4e8b\uff0c\u6211\u4ecd\u7136\u611f\u5174\u8da3\u3002" }
    ];
    const reverseQuestionIds = new Set([2, 5, 6, 11, 12, 14, 16, 17, 18, 20]);
    const answerOptions = [
        { value: 1, label: "\u6ca1\u6709\u6216\u5f88\u5c11\u65f6\u95f4", hint: "\u5c11\u4e8e 1 \u5929" },
        { value: 2, label: "\u5c0f\u90e8\u5206\u65f6\u95f4", hint: "1 \u5230 2 \u5929" },
        { value: 3, label: "\u76f8\u5f53\u591a\u65f6\u95f4", hint: "3 \u5230 4 \u5929" },
        { value: 4, label: "\u7edd\u5927\u90e8\u5206\u6216\u5168\u90e8\u65f6\u95f4", hint: "5 \u5230 7 \u5929" }
    ];
    const elements = {
        progressLabel: document.querySelector("[data-psych-progress-label]"),
        progressCount: document.querySelector("[data-psych-progress-count]"),
        progressHint: document.querySelector("[data-psych-progress-hint]"),
        progressFill: document.querySelector("[data-psych-progress-fill]"),
        navGrid: document.querySelector("[data-psych-nav-grid]"),
        questionNumber: document.querySelector("[data-psych-question-number]"),
        questionText: document.querySelector("[data-psych-question-text]"),
        optionList: document.querySelector("[data-psych-option-list]"),
        inlineMessage: document.querySelector("[data-psych-inline-message]"),
        prevButton: document.querySelector("[data-psych-prev]"),
        nextButton: document.querySelector("[data-psych-next]"),
        resetButtons: Array.from(document.querySelectorAll("[data-psych-reset]")),
        resultCard: document.querySelector("[data-psych-result-card]"),
        resultTime: document.querySelector("[data-psych-result-time]"),
        resultScore: document.querySelector("[data-psych-result-score]"),
        resultLevel: document.querySelector("[data-psych-result-level]"),
        resultSummary: document.querySelector("[data-psych-result-summary]"),
        resultNote: document.querySelector("[data-psych-result-note]")
    };

    let saveTimerId = null;
    let workspaceState = defaultWorkspaceState();

    function defaultPsychTest() {
        return {
            answers: Array.from({ length: questionCount }, () => 0),
            currentIndex: 0,
            lastCompletedAt: "",
            lastRawScore: 0,
            lastStandardScore: 0,
            lastLevel: "",
            lastSummary: "",
            lastSuggestion: "",
            lastSeverityKey: "",
            lastSafetyFlag: false,
            history: []
        };
    }

    function normalizePsychHistory(items) {
        if (!Array.isArray(items)) {
            return [];
        }

        return items
            .map(item => ({
                completedAt: String(item && item.completedAt ? item.completedAt : "").trim(),
                standardScore: Number(item && item.standardScore ? item.standardScore : 0)
            }))
            .filter(item => item.completedAt && item.standardScore > 0)
            .slice(0, 5);
    }

    function defaultWorkspaceState() {
        return {
            moodValue: "",
            moodLabel: "",
            moodCount: 0,
            journalContent: "",
            journalSavedAt: "",
            planItems: [],
            moodTreeItems: [],
            psychTest: defaultPsychTest()
        };
    }

    function escapeHtml(value) {
        return String(value || "")
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;")
            .replace(/'/g, "&#39;");
    }

    function normalizePsychTest(data) {
        const defaults = defaultPsychTest();
        if (!data || typeof data !== "object") {
            return defaults;
        }

        const answers = defaults.answers.map((_, index) => {
            const value = Array.isArray(data.answers) ? Number(data.answers[index]) : 0;
            return value >= 1 && value <= 4 ? value : 0;
        });
        const currentIndex = Number(data.currentIndex);
        const firstUnanswered = answers.findIndex(value => !value);

        return {
            answers,
            currentIndex: Number.isInteger(currentIndex) && currentIndex >= 0 && currentIndex < questionCount
                ? currentIndex
                : (firstUnanswered === -1 ? questionCount - 1 : firstUnanswered),
            lastCompletedAt: String(data.lastCompletedAt || ""),
            lastRawScore: Number(data.lastRawScore || 0),
            lastStandardScore: Number(data.lastStandardScore || 0),
            lastLevel: String(data.lastLevel || ""),
            lastSummary: String(data.lastSummary || ""),
            lastSuggestion: String(data.lastSuggestion || ""),
            lastSeverityKey: String(data.lastSeverityKey || ""),
            lastSafetyFlag: Boolean(data.lastSafetyFlag),
            history: normalizePsychHistory(data.history)
        };
    }

    function countAnswered() {
        return workspaceState.psychTest.answers.filter(value => value >= 1 && value <= 4).length;
    }

    function firstUnansweredIndex() {
        return workspaceState.psychTest.answers.findIndex(value => !value);
    }

    function scheduleSave() {
        if (saveTimerId) {
            window.clearTimeout(saveTimerId);
        }

        saveTimerId = window.setTimeout(saveState, 220);
    }

    async function loadState() {
        try {
            const response = await fetch(apiUrl, { cache: "no-store" });
            if (!response.ok) {
                return;
            }

            const data = await response.json();
            workspaceState = {
                moodValue: data.moodValue || "",
                moodLabel: data.moodLabel || "",
                moodCount: Number(data.moodCount || 0),
                journalContent: data.journalContent || "",
                journalSavedAt: data.journalSavedAt || "",
                planItems: Array.isArray(data.planItems) ? data.planItems : [],
                moodTreeItems: Array.isArray(data.moodTreeItems) ? data.moodTreeItems : [],
                psychTest: normalizePsychTest(data.psychTest)
            };
        } catch (error) {
        }
    }

    async function saveState() {
        saveTimerId = null;

        try {
            await fetch(apiUrl, {
                method: "POST",
                headers: {
                    "Content-Type": "application/x-www-form-urlencoded; charset=UTF-8"
                },
                body: new URLSearchParams({
                    moodValue: workspaceState.moodValue,
                    moodLabel: workspaceState.moodLabel,
                    moodCount: String(workspaceState.moodCount),
                    journalContent: workspaceState.journalContent,
                    journalSavedAt: workspaceState.journalSavedAt,
                    planItemsJson: JSON.stringify(workspaceState.planItems),
                    moodTreeItemsJson: JSON.stringify(workspaceState.moodTreeItems),
                    psychTestJson: JSON.stringify(workspaceState.psychTest)
                })
            });
        } catch (error) {
        }
    }

    function setInlineMessage(type, text) {
        if (!elements.inlineMessage) {
            return;
        }

        elements.inlineMessage.className = `message-box ${type} psych-inline-message`;
        elements.inlineMessage.textContent = text;
    }

    function goToQuestion(index) {
        const nextIndex = Math.max(0, Math.min(questionCount - 1, index));
        workspaceState.psychTest.currentIndex = nextIndex;
        render();
        scheduleSave();
    }

    function getResultPayload() {
        const answers = workspaceState.psychTest.answers;
        const rawScore = answers.reduce((total, answer, index) => {
            const question = questions[index];
            const score = reverseQuestionIds.has(question.id) ? 5 - answer : answer;
            return total + score;
        }, 0);
        const standardScore = Math.floor(rawScore * 1.25);
        const safetyFlag = answers[18] >= 3;
        let level = "\u5e38\u6a21\u8303\u56f4";
        let severityKey = "normal";
        let summary = "\u8fd9\u6b21\u7ed3\u679c\u63d0\u793a\u4f60\u8fd1\u4e00\u5468\u7684\u6291\u90c1\u76f8\u5173\u4f53\u9a8c\u6574\u4f53\u5904\u4e8e\u5e38\u6a21\u8303\u56f4\u5185\uff0c\u4f46\u4ecd\u7136\u53ef\u4ee5\u7ee7\u7eed\u5173\u6ce8\u81ea\u5df1\u7684\u7761\u7720\u3001\u538b\u529b\u548c\u60c5\u7eea\u53d8\u5316\u3002";
        let suggestion = "\u5982\u679c\u53ea\u662f\u77ed\u65f6\u75b2\u60eb\u6216\u538b\u529b\u6ce2\u52a8\uff0c\u53ef\u4ee5\u7ee7\u7eed\u4fdd\u6301\u89c4\u5f8b\u4f5c\u606f\u3001\u9002\u5ea6\u8fd0\u52a8\u548c\u60c5\u7eea\u8bb0\u5f55\u3002";

        if (standardScore >= 73) {
            level = "\u91cd\u5ea6\u6291\u90c1\u98ce\u9669\u63d0\u793a";
            severityKey = "severe";
            summary = "\u8fd9\u6b21\u7ed3\u679c\u63d0\u793a\u4f60\u8fd1\u671f\u7684\u4f4e\u843d\u3001\u65e0\u529b\u6216\u5931\u53bb\u5174\u8da3\u611f\u53d7\u53ef\u80fd\u5df2\u7ecf\u8f83\u91cd\uff0c\u503c\u5f97\u5c3d\u5feb\u8ba4\u771f\u5bf9\u5f85\u3002";
            suggestion = "\u5efa\u8bae\u5c3d\u5feb\u8054\u7cfb\u5fc3\u7406\u54a8\u8be2\u5e08\u3001\u7cbe\u795e\u79d1\u6216\u5fc3\u7406\u95e8\u8bca\u505a\u8fdb\u4e00\u6b65\u8bc4\u4f30\uff0c\u4e0d\u8981\u72ec\u81ea\u627f\u53d7\u3002";
        } else if (standardScore >= 63) {
            level = "\u4e2d\u5ea6\u6291\u90c1\u98ce\u9669\u63d0\u793a";
            severityKey = "moderate";
            summary = "\u8fd9\u6b21\u7ed3\u679c\u63d0\u793a\u4f60\u8fd1\u671f\u7684\u4f4e\u843d\u4f53\u9a8c\u5df2\u7ecf\u5bf9\u751f\u6d3b\u4ea7\u751f\u6bd4\u8f83\u660e\u663e\u7684\u5f71\u54cd\uff0c\u5efa\u8bae\u5c3d\u5feb\u5bfb\u6c42\u66f4\u7cfb\u7edf\u7684\u652f\u6301\u3002";
            suggestion = "\u53ef\u4ee5\u4f18\u5148\u9884\u7ea6\u5b66\u6821\u5fc3\u7406\u4e2d\u5fc3\u3001\u533b\u9662\u5fc3\u7406\u95e8\u8bca\u6216\u7cbe\u795e\u79d1\u8bc4\u4f30\uff0c\u66f4\u51c6\u786e\u5730\u4e86\u89e3\u73b0\u5728\u7684\u72b6\u6001\u3002";
        } else if (standardScore >= 53) {
            level = "\u8f7b\u5ea6\u6291\u90c1\u98ce\u9669\u63d0\u793a";
            severityKey = "mild";
            summary = "\u8fd9\u6b21\u7ed3\u679c\u63d0\u793a\u4f60\u8fd1\u671f\u5df2\u7ecf\u51fa\u73b0\u4e00\u5b9a\u7a0b\u5ea6\u7684\u60c5\u7eea\u4f4e\u843d\u6216\u5174\u8da3\u4e0b\u964d\uff0c\u9700\u8981\u66f4\u4e3b\u52a8\u5730\u7167\u987e\u81ea\u5df1\u3002";
            suggestion = "\u5efa\u8bae\u6301\u7eed\u89c2\u5bdf\u4e24\u5468\u5de6\u53f3\uff0c\u540c\u65f6\u8c03\u6574\u7761\u7720\u3001\u6d3b\u52a8\u548c\u793e\u4ea4\u8282\u594f\uff1b\u5982\u679c\u72b6\u6001\u6301\u7eed\uff0c\u8003\u8651\u9884\u7ea6\u4e13\u4e1a\u54a8\u8be2\u3002";
        }

        if (safetyFlag) {
            suggestion = "\u4f60\u5728\u201c\u5047\u82e5\u6211\u6b7b\u4e86\uff0c\u522b\u4eba\u4f1a\u8fc7\u5f97\u66f4\u597d\u201d\u8fd9\u4e00\u9898\u4e0a\u7684\u5f97\u5206\u8f83\u9ad8\u3002\u5982\u679c\u8fd9\u4e2a\u60f3\u6cd5\u9891\u7e41\u51fa\u73b0\u6216\u5df2\u7ecf\u8ba9\u4f60\u62c5\u5fc3\u81ea\u5df1\u7684\u5b89\u5168\uff0c\u8bf7\u7acb\u5373\u8054\u7cfb\u5bb6\u4eba\u3001\u670b\u53cb\u6216\u5f53\u5730\u7d27\u6025\u533b\u7597\u652f\u6301\u3002";
        }

        return {
            completedAt: new Date().toLocaleString("zh-CN", { hour12: false }),
            rawScore,
            standardScore,
            level,
            summary,
            suggestion,
            severityKey,
            safetyFlag
        };
    }

    function setAnswer(optionValue) {
        workspaceState.psychTest.answers[workspaceState.psychTest.currentIndex] = optionValue;
        render();
        scheduleSave();
    }

    function submitAnswers() {
        const missingIndex = firstUnansweredIndex();
        if (missingIndex !== -1) {
            setInlineMessage("error", `\u8fd8\u6709 ${questionCount - countAnswered()} \u9053\u9898\u6ca1\u6709\u5b8c\u6210\uff0c\u5df2\u5e2e\u4f60\u8df3\u5230\u7b2c\u4e00\u9053\u672a\u7b54\u9898\u3002`);
            goToQuestion(missingIndex);
            return;
        }

        const result = getResultPayload();
        workspaceState.psychTest.lastCompletedAt = result.completedAt;
        workspaceState.psychTest.lastRawScore = result.rawScore;
        workspaceState.psychTest.lastStandardScore = result.standardScore;
        workspaceState.psychTest.lastLevel = result.level;
        workspaceState.psychTest.lastSummary = result.summary;
        workspaceState.psychTest.lastSuggestion = result.suggestion;
        workspaceState.psychTest.lastSeverityKey = result.severityKey;
        workspaceState.psychTest.lastSafetyFlag = result.safetyFlag;
        workspaceState.psychTest.history = [
            {
                completedAt: result.completedAt,
                standardScore: result.standardScore
            },
            ...normalizePsychHistory(workspaceState.psychTest.history)
        ].slice(0, 5);

        render();
        scheduleSave();
        setInlineMessage("success", "\u7ed3\u679c\u5df2\u751f\u6210\u5e76\u4fdd\u5b58\u5230\u5de5\u4f5c\u53f0\uff0c\u4f60\u4e4b\u540e\u53ef\u4ee5\u968f\u65f6\u56de\u6765\u67e5\u770b\u3002");

        if (elements.resultCard) {
            elements.resultCard.hidden = false;
            elements.resultCard.scrollIntoView({ behavior: "smooth", block: "start" });
        }
    }

    function resetTest() {
        const answered = countAnswered();
        if (answered > 0 && !window.confirm("\u91cd\u65b0\u5f00\u59cb\u4f1a\u6e05\u7a7a\u5f53\u524d\u8fd9\u4e00\u8f6e\u7b54\u9898\u8fdb\u5ea6\uff0c\u4f46\u6700\u8fd1\u4e00\u6b21\u5df2\u5b8c\u6210\u7684\u7ed3\u679c\u4ecd\u4f1a\u4fdd\u7559\u3002\u786e\u8ba4\u7ee7\u7eed\u5417\uff1f")) {
            return;
        }

        workspaceState.psychTest.answers = Array.from({ length: questionCount }, () => 0);
        workspaceState.psychTest.currentIndex = 0;
        render();
        scheduleSave();
        setInlineMessage("info", "\u672c\u8f6e\u4f5c\u7b54\u5df2\u91cd\u7f6e\uff0c\u53ef\u4ee5\u4ece\u7b2c\u4e00\u9898\u91cd\u65b0\u5f00\u59cb\u3002");
    }

    function renderProgress() {
        if (!elements.progressLabel || !elements.progressCount || !elements.progressFill) {
            return;
        }

        const answered = countAnswered();
        const current = workspaceState.psychTest.currentIndex + 1;
        elements.progressLabel.textContent = `\u7b2c ${current} / ${questionCount} \u9898`;
        elements.progressCount.textContent = `${answered} / ${questionCount} \u5df2\u4f5c\u7b54`;
        elements.progressFill.style.width = `${Math.round((answered / questionCount) * 100)}%`;

        if (!elements.progressHint) {
            return;
        }

        if (answered === 0) {
            elements.progressHint.textContent = "\u4ece\u7b2c\u4e00\u9898\u5f00\u59cb\uff0c\u6309\u6700\u8fd1\u4e00\u5468\u7684\u771f\u5b9e\u611f\u53d7\u9009\u62e9\u7b54\u6848\u3002";
            return;
        }

        if (answered === questionCount) {
            elements.progressHint.textContent = "\u5df2\u7ecf\u5b8c\u6210\u5168\u90e8\u4f5c\u7b54\uff0c\u53ef\u4ee5\u70b9\u51fb\u201c\u63d0\u4ea4\u5e76\u67e5\u770b\u7ed3\u679c\u201d\u3002";
            return;
        }

        elements.progressHint.textContent = `\u8fd8\u5dee ${questionCount - answered} \u9053\u9898\uff0c\u7cfb\u7edf\u4f1a\u81ea\u52a8\u4fdd\u5b58\u5f53\u524d\u8fdb\u5ea6\u3002`;
    }

    function renderNav() {
        if (!elements.navGrid) {
            return;
        }

        elements.navGrid.innerHTML = "";
        workspaceState.psychTest.answers.forEach((answer, index) => {
            const button = document.createElement("button");
            button.type = "button";
            button.className = "psych-nav-btn";
            button.textContent = String(index + 1);
            if (answer) {
                button.classList.add("is-answered");
            }
            if (index === workspaceState.psychTest.currentIndex) {
                button.classList.add("is-current");
            }
            button.setAttribute("aria-label", `\u8df3\u8f6c\u5230\u7b2c ${index + 1} \u9898`);
            button.addEventListener("click", () => goToQuestion(index));
            elements.navGrid.appendChild(button);
        });
    }

    function renderQuestion() {
        if (!elements.questionNumber || !elements.questionText || !elements.optionList) {
            return;
        }

        const currentIndex = workspaceState.psychTest.currentIndex;
        const question = questions[currentIndex];
        const selected = workspaceState.psychTest.answers[currentIndex];

        elements.questionNumber.textContent = `\u7b2c ${question.id} \u9898`;
        elements.questionText.textContent = question.text;
        elements.optionList.innerHTML = "";

        answerOptions.forEach(option => {
            const button = document.createElement("button");
            button.type = "button";
            button.className = "psych-option-btn" + (selected === option.value ? " is-selected" : "");
            button.setAttribute("aria-pressed", selected === option.value ? "true" : "false");
            button.innerHTML = `
                <span class="psych-option-marker" aria-hidden="true"></span>
                <span class="psych-option-content">
                    <strong>${escapeHtml(option.label)}</strong>
                    <span>${escapeHtml(option.hint)}</span>
                </span>
            `;
            button.addEventListener("click", () => setAnswer(option.value));
            elements.optionList.appendChild(button);
        });

        if (elements.prevButton) {
            elements.prevButton.disabled = currentIndex === 0;
        }

        if (elements.nextButton) {
            elements.nextButton.textContent = currentIndex === questionCount - 1
                ? (countAnswered() === questionCount ? "\u63d0\u4ea4\u5e76\u67e5\u770b\u7ed3\u679c" : "\u53bb\u5b8c\u6210\u672a\u7b54\u9898")
                : "\u4e0b\u4e00\u9898";
        }

        if (selected) {
            setInlineMessage("success", "\u8fd9\u4e00\u9898\u5df2\u5b8c\u6210\u9009\u62e9\uff0c\u4f60\u53ef\u4ee5\u7ee7\u7eed\u4e0b\u4e00\u9898\uff0c\u4e5f\u53ef\u4ee5\u56de\u770b\u4e4b\u524d\u7684\u9898\u76ee\u3002");
        } else {
            setInlineMessage("info", "\u7ed3\u679c\u4f1a\u81ea\u52a8\u4fdd\u5b58\u5230\u4f60\u7684\u5de5\u4f5c\u53f0\uff0c\u53ef\u7a0d\u540e\u7ee7\u7eed\u5b8c\u6210\u3002");
        }
    }

    function renderResult() {
        if (!elements.resultCard || !elements.resultTime || !elements.resultScore || !elements.resultLevel || !elements.resultSummary) {
            return;
        }

        if (!workspaceState.psychTest.lastCompletedAt || workspaceState.psychTest.lastStandardScore <= 0) {
            elements.resultCard.hidden = true;
            return;
        }

        elements.resultCard.hidden = false;
        elements.resultTime.textContent = `\u6700\u8fd1\u5b8c\u6210\uff1a${workspaceState.psychTest.lastCompletedAt}`;
        elements.resultScore.textContent = String(workspaceState.psychTest.lastStandardScore);
        elements.resultLevel.textContent = workspaceState.psychTest.lastLevel;
        elements.resultLevel.className = `psych-level-badge is-${workspaceState.psychTest.lastSeverityKey || "normal"}`;
        elements.resultSummary.textContent = workspaceState.psychTest.lastSummary || "\u672c\u6b21\u7ed3\u679c\u5df2\u751f\u6210\u3002";
        if (elements.resultNote) {
            elements.resultNote.className = `message-box ${workspaceState.psychTest.lastSafetyFlag ? "error" : (workspaceState.psychTest.lastSeverityKey === "normal" ? "success" : "info")} psych-result-note`;
            elements.resultNote.textContent = workspaceState.psychTest.lastSuggestion || "\u8fd9\u4efd\u7ed3\u679c\u4e3b\u8981\u7528\u4e8e\u5e2e\u52a9\u4f60\u89c2\u5bdf\u8fd1\u671f\u72b6\u6001\uff0c\u4e0d\u4f5c\u4e3a\u4e34\u5e8a\u8bca\u65ad\u7ed3\u8bba\u3002";
        }
    }

    function render() {
        renderProgress();
        renderNav();
        renderQuestion();
        renderResult();
    }

    if (elements.prevButton) {
        elements.prevButton.addEventListener("click", () => goToQuestion(workspaceState.psychTest.currentIndex - 1));
    }

    if (elements.nextButton) {
        elements.nextButton.addEventListener("click", () => {
            if (workspaceState.psychTest.currentIndex === questionCount - 1) {
                submitAnswers();
                return;
            }

            goToQuestion(workspaceState.psychTest.currentIndex + 1);
        });
    }

    elements.resetButtons.forEach(button => {
        button.addEventListener("click", resetTest);
    });

    (async function init() {
        await loadState();
        render();
    })();
});
