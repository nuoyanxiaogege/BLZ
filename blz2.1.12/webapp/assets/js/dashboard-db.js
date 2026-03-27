document.addEventListener("DOMContentLoaded", () => {
    const apiUrl = "api/workspace-data.jsp";
    const psychQuestionCount = 20;
    const moodOptions = [
        { value: "calm", label: "\u5e73\u9759" },
        { value: "tired", label: "\u75b2\u60eb" },
        { value: "anxious", label: "\u7126\u8651" },
        { value: "low", label: "\u4f4e\u843d" },
        { value: "hopeful", label: "\u6709\u5e0c\u671b" }
    ];
    const moodLabelMap = moodOptions.reduce((map, option) => {
        map[option.value] = option.label;
        return map;
    }, {});
    const treeAnchors = [
        { x: 10.2, y: 53.2, rotation: -26 },
        { x: 17.8, y: 43.5, rotation: -22 },
        { x: 20.5, y: 35.5, rotation: -20 },
        { x: 26.8, y: 24.6, rotation: -14 },
        { x: 35.8, y: 12.8, rotation: -9 },
        { x: 43.2, y: 25.4, rotation: -7 },
        { x: 50.2, y: 8.8, rotation: -1 },
        { x: 57.3, y: 19.6, rotation: 5 },
        { x: 64.8, y: 11.8, rotation: 9 },
        { x: 72.2, y: 24.6, rotation: 14 },
        { x: 84.3, y: 35.8, rotation: 22 },
        { x: 88.4, y: 50.4, rotation: 28 },
        { x: 76.5, y: 57.4, rotation: 20 },
        { x: 64.6, y: 47.2, rotation: 13 },
        { x: 52.7, y: 39.2, rotation: 4 },
        { x: 39.3, y: 45.4, rotation: -7 },
        { x: 28.1, y: 58.3, rotation: -18 }
    ];
    const elements = {
        moodButtons: Array.from(document.querySelectorAll("[data-mood]")),
        moodStatus: document.querySelector("[data-mood-status]"),
        timerText: document.querySelector("[data-breathing-time]"),
        breathingHint: document.querySelector("[data-breathing-hint]"),
        breathingButton: document.querySelector("[data-breathing-start]"),
        journalInput: document.querySelector("[data-journal-input]"),
        journalSave: document.querySelector("[data-journal-save]"),
        journalTime: document.querySelector("[data-journal-time]"),
        planInput: document.querySelector("[data-plan-input]"),
        planAdd: document.querySelector("[data-plan-add]"),
        planList: document.querySelector("[data-plan-list]"),
        completedCount: document.querySelector("[data-completed-count]"),
        moodCount: document.querySelector("[data-mood-count]"),
        journalState: document.querySelector("[data-journal-state]"),
        treeScene: document.querySelector("[data-tree-scene]"),
        treeLeafLayer: document.querySelector("[data-tree-leaf-layer]"),
        treeEffectsLayer: document.querySelector("[data-tree-effects-layer]"),
        treeSummary: document.querySelector("[data-tree-summary]"),
        treeTotal: document.querySelector("[data-tree-total]"),
        treeLatest: document.querySelector("[data-tree-latest]"),
        treeAddButtons: Array.from(document.querySelectorAll("[data-tree-add-trigger]")),
        treeModal: document.querySelector("[data-tree-modal]"),
        treeModalTitle: document.querySelector("[data-tree-modal-title]"),
        treeForm: document.querySelector("[data-tree-form]"),
        treeDateInput: document.querySelector("[data-tree-date]"),
        treeMoodSelect: document.querySelector("[data-tree-mood]"),
        treeModalCloseButtons: Array.from(document.querySelectorAll("[data-tree-modal-close]")),
        treeMenu: document.querySelector("[data-tree-menu]"),
        treeDeleteButton: document.querySelector("[data-tree-delete]"),
        psychDashboardScore: document.querySelector("[data-psych-dashboard-score]"),
        psychDashboardStatus: document.querySelector("[data-psych-dashboard-status]"),
        psychDashboardTime: document.querySelector("[data-psych-dashboard-time]"),
        psychDashboardHistory: document.querySelector("[data-psych-dashboard-history]")
    };

    let timerId = null;
    let remainingSeconds = 60;
    let saveTimerId = null;
    let openMenuLeafId = null;
    let editingLeafId = null;
    let state = {
        moodValue: "",
        moodLabel: "",
        moodCount: 0,
        journalContent: "",
        journalSavedAt: "",
        planItems: defaultPlans(),
        moodTreeItems: [],
        psychTest: defaultPsychTest()
    };

    function defaultPlans() {
        const seed = Date.now();
        return [
            { id: seed, text: "\u5b8c\u6210\u4e00\u6b21\u60c5\u7eea\u7b7e\u5230", done: false },
            { id: seed + 1, text: "\u505a 1 \u5206\u949f\u547c\u5438\u7ec3\u4e60", done: false },
            { id: seed + 2, text: "\u5199\u4e0b\u4eca\u5929\u6700\u9700\u8981\u88ab\u7167\u987e\u7684\u4e00\u4ef6\u4e8b", done: false }
        ];
    }

    function defaultPsychTest() {
        return {
            answers: Array.from({ length: psychQuestionCount }, () => 0),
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

    function normalizePlanItems(items) {
        if (!Array.isArray(items) || !items.length) {
            return defaultPlans();
        }

        return items
            .map(item => ({
                id: Number(item.id) || Date.now() + Math.floor(Math.random() * 1000),
                text: String(item.text || "").trim(),
                done: Boolean(item.done)
            }))
            .filter(item => item.text);
    }

    function normalizeMoodTreeItems(items) {
        if (!Array.isArray(items)) {
            return [];
        }

        return items
            .map(item => {
                const dateValue = String(item.date || "").trim();
                const moodValue = String(item.moodValue || "").trim();
                const moodLabel = String(item.moodLabel || moodLabelMap[moodValue] || "").trim();

                return {
                    id: String(item.id || ""),
                    date: dateValue,
                    moodValue,
                    moodLabel
                };
            })
            .filter(item => item.id && item.date && moodLabelMap[item.moodValue]);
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
            currentIndex: Number.isInteger(currentIndex) && currentIndex >= 0 && currentIndex < psychQuestionCount
                ? currentIndex
                : (firstUnanswered === -1 ? psychQuestionCount - 1 : firstUnanswered),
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

    function countPsychAnswered() {
        return state.psychTest.answers.filter(value => value >= 1 && value <= 4).length;
    }

    function getTodayDateValue() {
        const now = new Date();
        const local = new Date(now.getTime() - now.getTimezoneOffset() * 60000);
        return local.toISOString().slice(0, 10);
    }

    function formatLeafDate(dateValue) {
        if (!dateValue) {
            return "";
        }

        const parts = dateValue.split("-");
        if (parts.length !== 3) {
            return dateValue;
        }

        return `${parts[1]}\u6708${parts[2]}\u65e5`;
    }

    function getLeafShortLabel(dateValue) {
        if (!dateValue) {
            return "";
        }

        const parts = dateValue.split("-");
        if (parts.length !== 3) {
            return dateValue;
        }

        return String(Number(parts[2]));
    }

    function escapeHtml(value) {
        return String(value || "")
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;")
            .replace(/'/g, "&#39;");
    }

    function scheduleSave() {
        if (saveTimerId) {
            window.clearTimeout(saveTimerId);
        }

        saveTimerId = window.setTimeout(saveState, 250);
    }

    async function loadState() {
        try {
            const response = await fetch(apiUrl, { cache: "no-store" });
            if (!response.ok) {
                return;
            }

            const data = await response.json();
            state = {
                moodValue: data.moodValue || "",
                moodLabel: data.moodLabel || "",
                moodCount: Number(data.moodCount || 0),
                journalContent: data.journalContent || "",
                journalSavedAt: data.journalSavedAt || "",
                planItems: normalizePlanItems(data.planItems),
                moodTreeItems: normalizeMoodTreeItems(data.moodTreeItems),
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
                    moodValue: state.moodValue,
                    moodLabel: state.moodLabel,
                    moodCount: String(state.moodCount),
                    journalContent: state.journalContent,
                    journalSavedAt: state.journalSavedAt,
                    planItemsJson: JSON.stringify(state.planItems),
                    moodTreeItemsJson: JSON.stringify(state.moodTreeItems),
                    psychTestJson: JSON.stringify(state.psychTest)
                })
            });
        } catch (error) {
        }
    }

    function renderPlan() {
        if (!elements.planList) {
            return;
        }

        elements.planList.innerHTML = "";
        let doneCount = 0;

        state.planItems.forEach(item => {
            if (item.done) {
                doneCount += 1;
            }

            const li = document.createElement("li");
            li.className = "plan-item" + (item.done ? " done" : "");
            li.innerHTML = `
                <input class="plan-check" type="checkbox" ${item.done ? "checked" : ""} aria-label="\u5b8c\u6210\u4e8b\u9879">
                <span class="plan-text"></span>
                <button class="plan-remove" type="button" aria-label="\u5220\u9664\u4e8b\u9879">\u5220\u9664</button>
            `;

            li.querySelector(".plan-text").textContent = item.text;
            li.querySelector(".plan-check").addEventListener("change", () => togglePlan(item.id));
            li.querySelector(".plan-remove").addEventListener("click", () => removePlan(item.id));
            elements.planList.appendChild(li);
        });

        if (elements.completedCount) {
            elements.completedCount.textContent = String(doneCount);
        }
    }

    function togglePlan(id) {
        state.planItems = state.planItems.map(item => (
            item.id === id
                ? { id: item.id, text: item.text, done: !item.done }
                : item
        ));
        renderPlan();
        scheduleSave();
    }

    function removePlan(id) {
        state.planItems = state.planItems.filter(item => item.id !== id);
        renderPlan();
        scheduleSave();
    }

    function addPlan() {
        if (!elements.planInput) {
            return;
        }

        const value = elements.planInput.value.trim();
        if (!value) {
            elements.planInput.focus();
            return;
        }

        state.planItems.unshift({
            id: Date.now(),
            text: value,
            done: false
        });

        elements.planInput.value = "";
        renderPlan();
        scheduleSave();
        elements.planInput.focus();
    }

    function setMood(moodValue, label) {
        state.moodValue = moodValue;
        state.moodLabel = label;
        state.moodCount += 1;

        if (elements.moodCount) {
            elements.moodCount.textContent = String(state.moodCount);
        }

        if (elements.moodStatus) {
            elements.moodStatus.textContent = `\u4eca\u5929\u7684\u72b6\u6001\u662f\uff1a${label}`;
        }

        elements.moodButtons.forEach(button => {
            button.classList.toggle("active", button.dataset.mood === moodValue);
        });

        scheduleSave();
    }

    function hydrateMood() {
        if (elements.moodCount) {
            elements.moodCount.textContent = String(state.moodCount);
        }

        elements.moodButtons.forEach(button => {
            button.classList.toggle("active", button.dataset.mood === state.moodValue);
        });

        if (!elements.moodStatus) {
            return;
        }

        if (!state.moodValue) {
            elements.moodStatus.textContent = "\u4eca\u5929\u8fd8\u6ca1\u6709\u7b7e\u5230\uff0c\u5148\u9009\u4e00\u4e2a\u6700\u63a5\u8fd1\u4f60\u72b6\u6001\u7684\u8bcd\u3002";
            return;
        }

        elements.moodStatus.textContent = state.moodLabel
            ? `\u4eca\u5929\u7684\u72b6\u6001\u662f\uff1a${state.moodLabel}`
            : "\u4eca\u5929\u5df2\u7ecf\u5b8c\u6210\u7b7e\u5230\u3002";
    }

    function resetBreathingDisplay() {
        remainingSeconds = 60;

        if (elements.timerText) {
            elements.timerText.textContent = "60";
        }

        if (elements.breathingHint) {
            elements.breathingHint.textContent = "\u5438\u6c14 4 \u79d2\u3001\u505c\u4f4f 2 \u79d2\u3001\u547c\u6c14 4 \u79d2\uff0c\u8ddf\u7740\u8282\u594f\u6162\u4e0b\u6765\u3002";
        }

        if (elements.breathingButton) {
            elements.breathingButton.textContent = "\u5f00\u59cb\u7ec3\u4e60";
        }

        timerId = null;
    }

    function startBreathing() {
        if (!elements.timerText || !elements.breathingHint || !elements.breathingButton) {
            return;
        }

        if (timerId) {
            window.clearInterval(timerId);
            resetBreathingDisplay();
            return;
        }

        elements.breathingHint.textContent = "\u8fdb\u884c\u4e2d\uff1a\u53ea\u8981\u8ddf\u7740\u547c\u5438\u8282\u594f\u6162\u4e0b\u6765\u5c31\u597d\uff0c\u4e0d\u9700\u8981\u8ffd\u6c42\u5b8c\u7f8e\u3002";
        elements.breathingButton.textContent = "\u505c\u6b62\u7ec3\u4e60";
        elements.timerText.textContent = String(remainingSeconds);

        timerId = window.setInterval(() => {
            remainingSeconds -= 1;
            elements.timerText.textContent = String(remainingSeconds);

            if (remainingSeconds <= 0) {
                window.clearInterval(timerId);
                elements.breathingHint.textContent = "\u7ec3\u4e60\u5b8c\u6210\uff0c\u7ed9\u81ea\u5df1\u4e00\u4e2a\u77ed\u6682\u7684\u505c\u987f\u548c\u80af\u5b9a\u3002";
                elements.breathingButton.textContent = "\u91cd\u65b0\u5f00\u59cb";
                timerId = null;
                remainingSeconds = 60;
            }
        }, 1000);
    }

    function hydrateJournal() {
        if (elements.journalInput) {
            elements.journalInput.value = state.journalContent;
        }

        if (elements.journalTime) {
            elements.journalTime.textContent = state.journalSavedAt
                ? `\u6700\u8fd1\u4fdd\u5b58\uff1a${state.journalSavedAt}`
                : "\u8fd8\u6ca1\u6709\u4fdd\u5b58\u8bb0\u5f55";
        }

        if (elements.journalState) {
            elements.journalState.textContent = state.journalContent
                ? "\u5df2\u4fdd\u5b58\u4e00\u6bb5\u7597\u6108\u8bb0\u5f55"
                : "\u5c1a\u672a\u4fdd\u5b58\u8bb0\u5f55";
        }
    }

    function saveJournal() {
        if (!elements.journalInput || !elements.journalTime || !elements.journalState) {
            return;
        }

        state.journalContent = elements.journalInput.value.trim();
        state.journalSavedAt = new Date().toLocaleString("zh-CN", { hour12: false });
        elements.journalTime.textContent = `\u6700\u8fd1\u4fdd\u5b58\uff1a${state.journalSavedAt}`;
        elements.journalState.textContent = state.journalContent
            ? "\u5df2\u4fdd\u5b58\u4e00\u6bb5\u7597\u6108\u8bb0\u5f55"
            : "\u672c\u6b21\u8bb0\u5f55\u5df2\u6e05\u7a7a";
        scheduleSave();
    }

    function renderPsychDashboard() {
        if (!elements.psychDashboardScore || !elements.psychDashboardStatus || !elements.psychDashboardTime) {
            return;
        }

        renderPsychDashboardHistory();

        const answeredCount = countPsychAnswered();

        if (state.psychTest.lastCompletedAt && state.psychTest.lastStandardScore > 0) {
            elements.psychDashboardScore.textContent = `SDS ${state.psychTest.lastStandardScore} \u5206`;
            elements.psychDashboardStatus.textContent = state.psychTest.lastLevel || "\u5df2\u5b8c\u6210\u6700\u8fd1\u4e00\u6b21\u6d4b\u8bc4";
            elements.psychDashboardTime.textContent = `\u6700\u8fd1\u5b8c\u6210\uff1a${state.psychTest.lastCompletedAt}`;
            return;
        }

        if (answeredCount > 0) {
            elements.psychDashboardScore.textContent = `${answeredCount} / ${psychQuestionCount}`;
            elements.psychDashboardStatus.textContent = "\u5fc3\u7406\u6d4b\u8bd5\u8fdb\u884c\u4e2d";
            elements.psychDashboardTime.textContent = `\u5f53\u524d\u505c\u7559\u5728\u7b2c ${state.psychTest.currentIndex + 1} \u9898`;
            return;
        }

        elements.psychDashboardScore.textContent = "\u672a\u5f00\u59cb";
        elements.psychDashboardStatus.textContent = "\u8fd8\u6ca1\u6709\u5b8c\u6210\u6700\u8fd1\u4e00\u6b21\u6d4b\u8bc4";
        elements.psychDashboardTime.textContent = "\u70b9\u51fb\u8fdb\u5165\u540e\u5373\u53ef\u5f00\u59cb\u4f5c\u7b54";
    }

    function renderPsychDashboardHistory() {
        if (!elements.psychDashboardHistory) {
            return;
        }

        const history = Array.isArray(state.psychTest.history) ? state.psychTest.history.slice(0, 5) : [];

        if (!history.length) {
            elements.psychDashboardHistory.innerHTML = "<li class=\"assessment-history-empty\">\u6682\u65e0\u6d4b\u8bd5\u8bb0\u5f55</li>";
            return;
        }

        elements.psychDashboardHistory.innerHTML = history.map(item => `
            <li class="assessment-history-item">
                <span>${escapeHtml(item.completedAt)}</span>
                <strong>SDS ${escapeHtml(item.standardScore)} \u5206</strong>
            </li>
        `).join("");
    }

    function sortTreeItems(items) {
        return [...items].sort((left, right) => {
            if (left.date !== right.date) {
                return left.date.localeCompare(right.date);
            }
            return left.id.localeCompare(right.id);
        });
    }

    function getTreePosition(index) {
        const anchor = treeAnchors[index % treeAnchors.length];
        const layer = Math.floor(index / treeAnchors.length);

        return {
            x: anchor.x + (layer % 2 === 0 ? 0 : 0.8),
            y: Math.max(anchor.y - layer * 1.4, 8),
            rotation: anchor.rotation + layer
        };
    }

    function renderMoodTree() {
        if (!elements.treeLeafLayer || !elements.treeSummary || !elements.treeTotal || !elements.treeLatest) {
            return;
        }

        const items = sortTreeItems(state.moodTreeItems);
        elements.treeLeafLayer.innerHTML = "";
        elements.treeTotal.textContent = String(items.length);

        if (!items.length) {
            elements.treeLatest.textContent = "\u8fd8\u6ca1\u6709\u8bb0\u5f55";
            elements.treeSummary.textContent = "\u73b0\u5728\u662f\u4e00\u68f5\u7a7a\u6811\u3002\u53ef\u4ee5\u70b9\u53f3\u4e0a\u89d2\u201c\u65b0\u589e\u6811\u53f6\u8bb0\u5f55\u201d\uff0c\u4e5f\u53ef\u4ee5\u76f4\u63a5\u70b9\u6811\u7684\u7a7a\u767d\u5904\u65b0\u589e\u3002";
            return;
        }

        const latestItem = items[items.length - 1];
        elements.treeLatest.textContent = `${formatLeafDate(latestItem.date)} · ${latestItem.moodLabel}`;
        elements.treeSummary.textContent = "\u6bcf\u7247\u6811\u53f6\u4ee3\u8868\u67d0\u4e00\u5929\u7684\u4e3b\u8981\u60c5\u7eea\u3002\u5de6\u952e\u7f16\u8f91\uff0c\u53f3\u952e\u5220\u9664\u3002";

        items.forEach((item, index) => {
            const position = getTreePosition(index);
            const leaf = document.createElement("button");
            leaf.type = "button";
            leaf.className = `tree-leaf mood-${item.moodValue}`;
            leaf.dataset.leafId = item.id;
            leaf.style.setProperty("--leaf-x", `${position.x}%`);
            leaf.style.setProperty("--leaf-y", `${position.y}%`);
            leaf.style.setProperty("--leaf-rotation", `${position.rotation}deg`);
            leaf.title = `${formatLeafDate(item.date)} · ${item.moodLabel}`;
            leaf.setAttribute("aria-label", `${formatLeafDate(item.date)}，${item.moodLabel}`);
            leaf.innerHTML = `<span>${escapeHtml(getLeafShortLabel(item.date))}</span>`;

            leaf.addEventListener("click", () => openTreeModal(item.id));
            leaf.addEventListener("contextmenu", event => showTreeMenu(event, item.id));
            elements.treeLeafLayer.appendChild(leaf);
        });
    }

    function openTreeModal(leafId) {
        if (!elements.treeModal || !elements.treeModalTitle || !elements.treeDateInput || !elements.treeMoodSelect) {
            return;
        }

        hideTreeMenu();

        const currentLeaf = state.moodTreeItems.find(item => item.id === leafId) || null;
        editingLeafId = currentLeaf ? currentLeaf.id : null;
        elements.treeModalTitle.textContent = currentLeaf ? "\u7f16\u8f91\u8fd9\u7247\u6811\u53f6" : "\u8bb0\u5f55\u4e00\u7247\u65b0\u7684\u6811\u53f6";
        elements.treeDateInput.value = currentLeaf ? currentLeaf.date : getTodayDateValue();
        elements.treeMoodSelect.value = currentLeaf
            ? currentLeaf.moodValue
            : (state.moodValue || "calm");
        elements.treeModal.hidden = false;
        document.body.classList.add("tree-modal-open");

        window.setTimeout(() => {
            elements.treeDateInput.focus();
        }, 10);
    }

    function closeTreeModal() {
        if (!elements.treeModal) {
            return;
        }

        editingLeafId = null;
        elements.treeModal.hidden = true;
        document.body.classList.remove("tree-modal-open");
    }

    function saveMoodTreeEntry(event) {
        event.preventDefault();

        if (!elements.treeDateInput || !elements.treeMoodSelect) {
            return;
        }

        const dateValue = elements.treeDateInput.value;
        const moodValue = elements.treeMoodSelect.value;
        if (!dateValue || !moodLabelMap[moodValue]) {
            return;
        }

        const existingForDate = state.moodTreeItems.find(item => item.date === dateValue && item.id !== editingLeafId);
        const entryId = editingLeafId || (existingForDate ? existingForDate.id : `leaf-${Date.now()}-${Math.random().toString(36).slice(2, 8)}`);
        const nextItem = {
            id: entryId,
            date: dateValue,
            moodValue,
            moodLabel: moodLabelMap[moodValue]
        };

        state.moodTreeItems = state.moodTreeItems
            .filter(item => item.id !== editingLeafId && item.date !== dateValue)
            .concat(nextItem);

        renderMoodTree();
        closeTreeModal();
        scheduleSave();
    }

    function showTreeMenu(event, leafId) {
        if (!elements.treeMenu) {
            return;
        }

        event.preventDefault();
        openMenuLeafId = leafId;
        elements.treeMenu.hidden = false;

        const menuWidth = 170;
        const menuHeight = 56;
        const left = Math.min(event.clientX, window.innerWidth - menuWidth - 12);
        const top = Math.min(event.clientY, window.innerHeight - menuHeight - 12);

        elements.treeMenu.style.left = `${Math.max(12, left)}px`;
        elements.treeMenu.style.top = `${Math.max(12, top)}px`;
    }

    function hideTreeMenu() {
        if (!elements.treeMenu) {
            return;
        }

        elements.treeMenu.hidden = true;
        openMenuLeafId = null;
    }

    function deleteMoodTreeLeaf() {
        if (!openMenuLeafId || !elements.treeLeafLayer) {
            hideTreeMenu();
            return;
        }

        const leafId = openMenuLeafId;
        hideTreeMenu();

        const targetLeaf = elements.treeLeafLayer.querySelector(`[data-leaf-id="${leafId}"]`);
        if (!targetLeaf) {
            state.moodTreeItems = state.moodTreeItems.filter(item => item.id !== leafId);
            renderMoodTree();
            scheduleSave();
            return;
        }

        const fallingLeaf = targetLeaf.cloneNode(true);
        fallingLeaf.removeAttribute("data-leaf-id");
        fallingLeaf.setAttribute("aria-hidden", "true");
        fallingLeaf.tabIndex = -1;
        fallingLeaf.classList.add("is-falling");
        fallingLeaf.style.setProperty("--fall-x", `${Math.round(Math.random() * 32 - 16)}px`);
        fallingLeaf.style.setProperty("--fall-rotate-end", `${Math.round(Math.random() * 18 + 34)}deg`);

        if (elements.treeEffectsLayer) {
            elements.treeEffectsLayer.appendChild(fallingLeaf);
        }

        state.moodTreeItems = state.moodTreeItems.filter(item => item.id !== leafId);
        renderMoodTree();
        scheduleSave();

        window.setTimeout(() => {
            fallingLeaf.remove();
        }, 2700);
    }

    elements.moodButtons.forEach(button => {
        button.addEventListener("click", () => {
            setMood(button.dataset.mood, button.dataset.label);
        });
    });

    if (elements.breathingButton) {
        elements.breathingButton.addEventListener("click", startBreathing);
    }

    if (elements.journalSave) {
        elements.journalSave.addEventListener("click", saveJournal);
    }

    if (elements.planAdd) {
        elements.planAdd.addEventListener("click", addPlan);
    }

    if (elements.planInput) {
        elements.planInput.addEventListener("keydown", event => {
            if (event.key === "Enter") {
                event.preventDefault();
                addPlan();
            }
        });
    }

    elements.treeAddButtons.forEach(button => {
        button.addEventListener("click", () => openTreeModal(null));
    });

    if (elements.treeScene) {
        elements.treeScene.addEventListener("click", event => {
            if (event.target.closest("[data-leaf-id]")) {
                return;
            }
            openTreeModal(null);
        });
    }

    elements.treeModalCloseButtons.forEach(button => {
        button.addEventListener("click", closeTreeModal);
    });

    if (elements.treeForm) {
        elements.treeForm.addEventListener("submit", saveMoodTreeEntry);
    }

    if (elements.treeDeleteButton) {
        elements.treeDeleteButton.addEventListener("click", deleteMoodTreeLeaf);
    }

    document.addEventListener("click", event => {
        const target = event.target;

        if (elements.treeMenu && !elements.treeMenu.hidden && !elements.treeMenu.contains(target)) {
            hideTreeMenu();
        }
    });

    document.addEventListener("keydown", event => {
        if (event.key === "Escape") {
            hideTreeMenu();
            closeTreeModal();
        }
    });

    window.addEventListener("resize", hideTreeMenu);
    window.addEventListener("scroll", hideTreeMenu, true);

    (async function init() {
        await loadState();
        hydrateMood();
        hydrateJournal();
        renderPlan();
        renderMoodTree();
        renderPsychDashboard();
        resetBreathingDisplay();
    })();
});
