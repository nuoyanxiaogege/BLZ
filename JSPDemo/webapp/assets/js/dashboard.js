document.addEventListener("DOMContentLoaded", () => {
    const username = document.body.dataset.username || "guest";
    const moodButtons = Array.from(document.querySelectorAll("[data-mood]"));
    const moodStatus = document.querySelector("[data-mood-status]");
    const timerText = document.querySelector("[data-breathing-time]");
    const breathingHint = document.querySelector("[data-breathing-hint]");
    const breathingButton = document.querySelector("[data-breathing-start]");
    const journalInput = document.querySelector("[data-journal-input]");
    const journalSave = document.querySelector("[data-journal-save]");
    const journalTime = document.querySelector("[data-journal-time]");
    const planInput = document.querySelector("[data-plan-input]");
    const planAdd = document.querySelector("[data-plan-add]");
    const planList = document.querySelector("[data-plan-list]");
    const completedCount = document.querySelector("[data-completed-count]");
    const moodCount = document.querySelector("[data-mood-count]");
    const journalState = document.querySelector("[data-journal-state]");

    const storageKeys = {
        mood: `healing-mood-${username}`,
        moodCount: `healing-mood-count-${username}`,
        journal: `healing-journal-${username}`,
        journalTime: `healing-journal-time-${username}`,
        plan: `healing-plan-${username}`
    };

    let timerId = null;
    let remainingSeconds = 60;
    let planItems = loadPlan();

    function loadPlan() {
        try {
            const saved = localStorage.getItem(storageKeys.plan);
            if (saved) {
                return JSON.parse(saved);
            }
        } catch (error) {
        }

        return [
            { id: Date.now(), text: "完成一次情绪签到", done: false },
            { id: Date.now() + 1, text: "做 1 分钟呼吸练习", done: false },
            { id: Date.now() + 2, text: "写下今天最需要被照顾的一件事", done: false }
        ];
    }

    function savePlan() {
        localStorage.setItem(storageKeys.plan, JSON.stringify(planItems));
    }

    function renderPlan() {
        planList.innerHTML = "";
        let doneCount = 0;

        planItems.forEach(item => {
            if (item.done) {
                doneCount += 1;
            }

            const li = document.createElement("li");
            li.className = "plan-item" + (item.done ? " done" : "");
            li.innerHTML = `
                <input class="plan-check" type="checkbox" ${item.done ? "checked" : ""} aria-label="完成事项">
                <span class="plan-text"></span>
                <button class="plan-remove" type="button" aria-label="删除事项">删除</button>
            `;

            li.querySelector(".plan-text").textContent = item.text;
            li.querySelector(".plan-check").addEventListener("change", () => togglePlan(item.id));
            li.querySelector(".plan-remove").addEventListener("click", () => removePlan(item.id));
            planList.appendChild(li);
        });

        completedCount.textContent = String(doneCount);
    }

    function togglePlan(id) {
        planItems = planItems.map(item => item.id === id ? { ...item, done: !item.done } : item);
        savePlan();
        renderPlan();
    }

    function removePlan(id) {
        planItems = planItems.filter(item => item.id !== id);
        savePlan();
        renderPlan();
    }

    function addPlan() {
        const value = planInput.value.trim();
        if (!value) {
            planInput.focus();
            return;
        }

        planItems.unshift({
            id: Date.now(),
            text: value,
            done: false
        });

        planInput.value = "";
        savePlan();
        renderPlan();
        planInput.focus();
    }

    function setMood(moodValue, label) {
        localStorage.setItem(storageKeys.mood, moodValue);
        const count = Number(localStorage.getItem(storageKeys.moodCount) || "0") + 1;
        localStorage.setItem(storageKeys.moodCount, String(count));
        moodCount.textContent = String(count);
        moodStatus.textContent = `今天的状态：${label}`;
        moodButtons.forEach(button => button.classList.toggle("active", button.dataset.mood === moodValue));
    }

    function hydrateMood() {
        const moodValue = localStorage.getItem(storageKeys.mood);
        const count = Number(localStorage.getItem(storageKeys.moodCount) || "0");
        moodCount.textContent = String(count);

        if (!moodValue) {
            moodStatus.textContent = "今天还没有签到，先选一个最接近你状态的词。";
            return;
        }

        const activeButton = moodButtons.find(button => button.dataset.mood === moodValue);
        if (activeButton) {
            activeButton.classList.add("active");
            moodStatus.textContent = `今天的状态：${activeButton.dataset.label}`;
        }
    }

    function resetBreathingDisplay() {
        remainingSeconds = 60;
        timerText.textContent = "60";
        breathingHint.textContent = "吸气 4 秒、停留 2 秒、呼气 4 秒，跟着节奏慢下来。";
        breathingButton.textContent = "开始练习";
        timerId = null;
    }

    function startBreathing() {
        if (timerId) {
            window.clearInterval(timerId);
            resetBreathingDisplay();
            return;
        }

        breathingHint.textContent = "进行中：跟着你的呼吸，不需要追求完美。";
        breathingButton.textContent = "停止练习";
        timerText.textContent = String(remainingSeconds);

        timerId = window.setInterval(() => {
            remainingSeconds -= 1;
            timerText.textContent = String(remainingSeconds);

            if (remainingSeconds <= 0) {
                window.clearInterval(timerId);
                breathingHint.textContent = "练习完成，给自己一个短暂停顿。";
                breathingButton.textContent = "重新开始";
                timerId = null;
                remainingSeconds = 60;
            }
        }, 1000);
    }

    function hydrateJournal() {
        const savedJournal = localStorage.getItem(storageKeys.journal) || "";
        const savedTime = localStorage.getItem(storageKeys.journalTime) || "";
        journalInput.value = savedJournal;
        journalTime.textContent = savedTime ? `最近保存：${savedTime}` : "还没有保存记录";
        journalState.textContent = savedJournal ? "已保存一段疗愈记录" : "尚未保存记录";
    }

    function saveJournal() {
        const content = journalInput.value.trim();
        const timestamp = new Date().toLocaleString("zh-CN", { hour12: false });
        localStorage.setItem(storageKeys.journal, content);
        localStorage.setItem(storageKeys.journalTime, timestamp);
        journalTime.textContent = `最近保存：${timestamp}`;
        journalState.textContent = content ? "已保存一段疗愈记录" : "已清空本次记录";
    }

    moodButtons.forEach(button => {
        button.addEventListener("click", () => {
            setMood(button.dataset.mood, button.dataset.label);
        });
    });

    if (breathingButton) {
        breathingButton.addEventListener("click", startBreathing);
    }

    if (journalSave) {
        journalSave.addEventListener("click", saveJournal);
    }

    if (planAdd) {
        planAdd.addEventListener("click", addPlan);
    }

    if (planInput) {
        planInput.addEventListener("keydown", event => {
            if (event.key === "Enter") {
                addPlan();
            }
        });
    }

    hydrateMood();
    hydrateJournal();
    renderPlan();
    resetBreathingDisplay();
});
