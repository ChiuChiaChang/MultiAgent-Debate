<%@ Page Language="C#" AutoEventWireup="true" %>
<%@ Import Namespace="System.Net.Http" %>
<%@ Import Namespace="System.Text" %>
<%@ Import Namespace="Newtonsoft.Json" %>
<%@ Import Namespace="Newtonsoft.Json.Linq" %>

<script runat="server">
    private const string ApiUrl = "http://10.168.3.57:8000/v1/chat/completions";

    [System.Web.Services.WebMethod]
    public static string CallAI(string prompt, string systemRole)
    {
        try {
            using (var client = new HttpClient()) {
                client.Timeout = TimeSpan.FromSeconds(150); 
                var payload = new {
                    model = "google/gemma-4-31B-it",
                    messages = new[] {
                        new { role = "system", content = systemRole },
                        new { role = "user", content = prompt }
                    },
                    temperature = 0.8
                };
                var content = new StringContent(JsonConvert.SerializeObject(payload), Encoding.UTF8, "application/json");
                var response = client.PostAsync(ApiUrl, content).Result;
                return JObject.Parse(response.Content.ReadAsStringAsync().Result)["choices"][0]["message"]["content"].ToString();
            }
        } catch (Exception ex) { return "Error: " + ex.Message; }
    }
</script>

<!DOCTYPE html>
<html lang="zh-Hant">
<head runat="server">
    <meta charset="UTF-8" />
    <title>AI 巔峰變論：職人深度評判版</title>
    
    <script src="https://cdn.jsdelivr.net/npm/marked/marked.min.js"></script>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/katex@0.16.0/dist/katex.min.css">
    <script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.0/dist/katex.min.js"></script>
    <script defer src="https://cdn.jsdelivr.net/npm/katex@0.16.0/dist/contrib/auto-render.min.js"></script>

    <style>
        :root { --pro-color: #00d2ff; --con-color: #ff4b2b; --bg: #050505; --accent: #ffd700; }
        body { background: var(--bg); color: #fff; font-family: "Segoe UI", "Microsoft JhengHei", sans-serif; margin: 0; overflow: hidden; height: 100vh; display: flex; flex-direction: column; }
        
        .nav { background: #111; padding: 10px 25px; display: flex; align-items: center; gap: 15px; border-bottom: 2px solid #333; height: 65px; box-sizing: border-box; }
        #topicInput { flex: 1; padding: 10px; border-radius: 5px; border: 1px solid #444; background: #222; color: #fff; font-size: 15px; }
        
        .rate-container { width: 300px; height: 26px; background: #222; border-radius: 13px; overflow: hidden; display: flex; border: 1px solid #444; box-shadow: inset 0 0 10px #000; }
        #proBar { background: var(--pro-color); transition: 1s; display: flex; align-items: center; justify-content: center; font-size: 11px; color: #000; font-weight: bold; text-shadow: 0 0 2px rgba(255,255,255,0.5); }
        #conBar { background: var(--con-color); transition: 1s; display: flex; align-items: center; justify-content: center; font-size: 11px; font-weight: bold; text-shadow: 0 0 2px rgba(0,0,0,0.8); }
        .rate-delta { margin-left: 5px; font-size: 0.9em; }
        .delta-up { color: #000000; font-weight: 900; }
        .delta-down { color: #ffffff; font-weight: 900; }

        .main-arena { display: flex; flex: 1; gap: 15px; padding: 15px; height: calc(100vh - 460px); min-height: 200px; }
        .podium { flex: 1; background: rgba(255,255,255,0.02); border-radius: 15px; display: flex; flex-direction: column; border-top: 5px solid #444; position: relative; overflow: hidden; }
        
        .side-header { padding: 12px 20px; font-weight: bold; display: flex; justify-content: space-between; align-items: center; font-size: 1.1em; box-shadow: 0 4px 10px rgba(0,0,0,0.5); white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
        .side-header span:first-child { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; max-width: 80%; }
        .count-badge { background: rgba(0,0,0,0.4); padding: 4px 12px; border-radius: 15px; font-size: 0.85em; border: 1px solid rgba(255,255,255,0.3); font-weight: normal; flex-shrink: 0; }

        .msg-flow { flex: 1; padding: 20px; overflow-y: auto; display: flex; flex-direction: column; scroll-behavior: smooth; }
        .msg-box { margin-bottom: 20px; padding: 18px; background: rgba(255,255,255,0.05); border-radius: 12px; border-left: 4px solid #777; line-height: 1.8; position: relative; }

        .thinking-indicator { padding: 15px; background: rgba(255,255,255,0.02); border-radius: 12px; font-style: italic; color: #aaa; display: flex; align-items: center; gap: 10px; margin-bottom: 20px; border: 1px dashed #555; }
        .dot-flashing { position: relative; width: 6px; height: 6px; border-radius: 3px; background-color: var(--accent); animation: dot-flashing 1s infinite linear alternate; animation-delay: 0.5s; }
        .dot-flashing::before, .dot-flashing::after { content: ''; display: inline-block; position: absolute; top: 0; width: 6px; height: 6px; border-radius: 3px; background-color: var(--accent); animation: dot-flashing 1s infinite alternate; }
        .dot-flashing::before { left: -12px; animation-delay: 0s; }
        .dot-flashing::after { left: 12px; animation-delay: 1s; }
        @keyframes dot-flashing { 0% { background-color: var(--accent); } 50%, 100% { background-color: rgba(255,215,0,0.2); } }

        .jury-bar { height: 380px; background: radial-gradient(circle at 50% 100%, #151515 0%, #000 100%); position: relative; border-top: 2px solid #444; }
        .juror { position: absolute; text-align: center; transition: all 1.8s cubic-bezier(0.2, 0, 0.2, 1); width: 80px; cursor: pointer; z-index: 10; }
        .juror:hover { transform: scale(1.3) translateY(-10px) !important; z-index: 1000 !important; }
        .row-0 { bottom: 40px; z-index: 300; }
        .row-1 { bottom: 140px; z-index: 200; }
        .row-2 { bottom: 240px; z-index: 100; }

        .juror-emoji { font-size: 2.8em; display: block; filter: drop-shadow(0 0 10px #000); }
        .juror-label { font-size: 13px; color: #ffffff; font-weight: bold; margin-top: 8px; text-shadow: 1px 1px 4px #000; }
        
        .reason-bubble { position: absolute; bottom: 85px; left: 50%; transform: translateX(-50%); background: rgba(0,0,0,0.95); color: #fff; border: 1px solid var(--accent); padding: 8px 12px; border-radius: 8px; font-size: 12px; width: 180px; opacity: 0; transition: 0.3s; z-index: 100; pointer-events: none; box-shadow: 0 5px 15px rgba(0,0,0,0.8); line-height: 1.4; word-wrap: break-word; }
        .reason-bubble::after { content: ''; position: absolute; top: 100%; left: 50%; margin-left: -6px; border-width: 6px; border-style: solid; border-color: var(--accent) transparent transparent transparent; }

        #juryThinking { position: absolute; top: 15px; left: 50%; transform: translateX(-50%); background: rgba(0,0,0,0.85); border: 1px solid var(--accent); padding: 10px 25px; border-radius: 30px; display: none; align-items: center; gap: 15px; z-index: 1000; color: var(--accent); font-weight: bold; box-shadow: 0 5px 15px rgba(0,0,0,0.5); }

        .modal-window { 
            display: none; 
            flex-direction: column; 
            position: fixed; z-index: 2000; background: #1a1a1a; color: #fff; border-radius: 15px; box-shadow: 0 0 100px #000; border: 2px solid #444; overflow: hidden; resize: both; 
        }
        .window-header { flex-shrink: 0; background: #333; padding: 12px 20px; cursor: move; display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #444; }
        .window-content { flex: 1; padding: 30px; overflow-y: auto; box-sizing: border-box; }
        .window-footer { flex-shrink: 0; height: 70px; background: #222; border-top: 1px solid #333; display: flex; align-items: center; justify-content: flex-end; padding: 0 25px; box-sizing: border-box; }

        .btn { padding: 12px 28px; border: none; border-radius: 8px; cursor: pointer; font-weight: bold; transition: 0.3s; }
        .btn-gold { background: var(--accent); color: #000; }
        .btn-battle { background: linear-gradient(45deg, #f39c12, #d35400); color: #fff; font-size: 1.1em; animation: pulse 2s infinite; }
        @keyframes pulse { 0%, 100% { transform: scale(1); } 50% { transform: scale(1.05); } }
        
        table { border-collapse: collapse; width: 100%; margin: 15px 0; font-size: 0.9em; border: 1px solid #444; background: rgba(0,0,0,0.3); }
        th { background: #222; color: var(--accent); padding: 12px; border: 1px solid #444; text-align: left; }
        td { padding: 10px; border: 1px solid #444; color: #ddd; }
        strong { color: var(--accent) !important; font-weight: 800; }
        
        .cursor { display: inline-block; width: 8px; height: 1.2em; background: var(--accent); margin-left: 5px; animation: blink 0.8s infinite; vertical-align: middle; }
        @keyframes blink { 50% { opacity: 0; } }
        .loader-overlay { display: none; position: fixed; top:0; left:0; width:100%; height:100%; background:rgba(0,0,0,0.9); z-index: 5000; align-items: center; justify-content: center; flex-direction: column; }
    </style>
</head>
<body>
    <form id="form1" runat="server">
        <asp:ScriptManager ID="SM1" runat="server" EnablePageMethods="true" />
        
        <div id="globalOverlay" class="loader-overlay">
            <div style="width:50px; height:50px; border:5px solid #333; border-top:5px solid var(--accent); border-radius:50%; animation: spin 1s linear infinite;"></div>
            <div id="overlayText" style="margin-top:20px; color:var(--accent); font-weight:bold;">議院正在處理請求...</div>
        </div>

        <div class="app-container">
            <div class="nav">
                <div style="font-weight:bold; color:var(--accent); font-size:1.4em;">🏛️ 聖魔審判議院</div>
                <input type="text" id="topicInput" placeholder="在此輸入大眾關心的議題...">
                <button type="button" class="btn btn-gold" id="btnInit" onclick="handleAction()">1. 議題分析</button>
                <div class="rate-container">
                    <div id="proBar" style="width:50%;">正方 50%</div>
                    <div id="conBar" style="width:50%;">反方 50%</div>
                </div>
                <button type="button" class="btn" style="background:#ff4b2b; color:#fff; display:none;" id="btnEnd" onclick="requestStop()">結束審判出具報告</button>
            </div>

            <div class="main-arena">
                <div id="proPodium" class="podium">
                    <div id="proHeader" class="side-header" style="background:var(--pro-color); color:#000;">
                        <span id="proTitleText">👼 正方 (等待中)</span>
                        <span id="proCount" class="count-badge">發言: 0 次</span>
                    </div>
                    <div id="proLog" class="msg-flow"></div>
                </div>
                <div id="conPodium" class="podium">
                    <div id="conHeader" class="side-header" style="background:var(--con-color); color:#fff;">
                        <span id="conTitleText">👿 反方 (等待中)</span>
                        <span id="conCount" class="count-badge">發言: 0 次</span>
                    </div>
                    <div id="conLog" class="msg-flow"></div>
                </div>
            </div>

            <div class="jury-bar" id="juryArena">
                <div id="juryThinking">
                    <span>51 位職人正在用專業視角點評雙方邏輯...</span>
                    <div class="dot-flashing"></div>
                </div>
            </div>
        </div>

        <div id="confirmModal" class="modal-window" style="width:80%; height:85%; top:7.5%; left:10%;">
            <div class="window-header" id="modalHeader">
                <div style="color:var(--accent); font-weight:bold;">🔍 Gemma-4 議題通俗解構</div>
                <div onclick="closeConfirm()" style="cursor:pointer; font-size:24px;">×</div>
            </div>
            <div id="confirmContent" class="window-content"></div>
            <div class="window-footer" id="confirmFooter" style="display:none;">
                <button type="button" class="btn btn-battle" onclick="startBattle()">確認立場，正式開戰！</button>
            </div>
        </div>

        <div id="jurorDetailModal" class="modal-window" style="width:550px; height:600px; left:50%; top:15%; transform: translateX(-50%);">
            <div class="window-header">
                <div id="detailTitle" style="color:var(--accent); font-weight:bold;">專家職業觀點與整體看法</div>
                <div onclick="document.getElementById('jurorDetailModal').style.display='none'" style="cursor:pointer; font-size:20px;">×</div>
            </div>
            <div class="window-content" id="detailContent"></div>
        </div>

        <div id="reportModal" class="modal-window" style="width:90%; height:85%; top:7.5%; left:5%; background:#fff; color:#222;">
            <div class="window-header" style="background:#f0f0f0; color:#000;">
                <div style="font-weight:bold; font-size:1.2em;">📋 聖魔大審判：終局完整報告</div>
                <div>
                    <button type="button" class="btn" style="background:#ddd; color:#000; padding:8px 15px;" onclick="window.print()">🖨️ 列印 / PDF</button>
                    <button type="button" class="btn btn-gold" style="padding:8px 15px;" onclick="location.reload()">重新開始</button>
                </div>
            </div>
            <div class="window-content" id="reportFrame" style="font-size:14px; line-height:1.6;"></div>
        </div>

        <div id="helpModal" class="modal-window" style="width:500px; height:450px; left:50%; top:50%; transform: translate(-50%, -50%); display:flex;">
            <div class="window-header"><div>📖 議院操作指引</div></div>
            <div class="window-content" id="helpContent"></div>
            <div class="window-footer"><button type="button" class="btn btn-gold" onclick="closeHelp()">進入議院</button></div>
        </div>
    </form>

    <script>
        const jobs = [{ n: '軍人', e: '🪖' }, { n: '律師', e: '⚖️' }, { n: '工程師', e: '💻' }, { n: '醫生', e: '🩺' }, { n: '教師', e: '🧑‍🏫' }, { n: '警察', e: '👮' }, { n: '科學家', e: '🧪' }, { n: '心理師', e: '🧠' }, { n: '農夫', e: '👨‍🌾' }, { n: '記者', e: '🎤' }, { n: 'CEO', e: '💼' }, { n: '外送員', e: '🛵' }, { n: '藝術家', e: '🎨' }, { n: '學生', e: '🎒' }, { n: '建築師', e: '🏗️' }, { n: '消防員', e: '👨‍🚒' }, { n: '鋼琴家', e: '🎹' }, { n: '護理師', e: '💊' }, { n: '司機', e: '🚗' }, { n: '主廚', e: '👨‍🍳' }, { n: '運動員', e: '🏃' }, { n: '機師', e: '👨‍✈️' }, { n: '理髮師', e: '💈' }, { n: '作家', e: '✍️' }, { n: '攝影師', e: '📷' }, { n: '法官', e: '👨‍⚖️' }, { n: '獸醫', e: '🐶' }, { n: '電競員', e: '🎮' }, { n: '漁夫', e: '🎣' }, { n: '木工', e: '🔨' }, { n: '模特兒', e: '💃' }, { n: '政治家', e: '🏛️' }, { n: '宇航員', e: '🚀' }, { n: '收銀員', e: '🛒' }, { n: '清潔工', e: '🧹' }, { n: '探險家', e: '🧭' }, { n: '藥劑師', e: '🧪' }, { n: '神職', e: '⛪' }, { n: '占卜師', e: '🔮' }, { n: '導遊', e: '🚩' }, { n: '網紅', e: '📸' }, { n: '考古學', e: '🦴' }, { n: '調酒師', e: '🍸' }, { n: '園丁', e: '✂️' }, { n: '鎖匠', e: '🔑' }, { n: '保全', e: '🛡️' }, { n: '快遞員', e: '📦' }, { n: '翻譯官', e: '🗣️' }, { n: '哲學家', e: '🗿' }, { n: '程式員', e: '⌨️' }, { n: '總裁', e: '💎' }];

        let jurorData = jobs.map((j, i) => ({
            name: j.n, emoji: j.e, row: Math.floor(i / 17), initialLeft: `${(100 / 18) * ((i % 17) + 1)}%`,
            verdict: "", lastReason: "", lastProEval: "", lastConEval: "", lastOverall: "",
            proVotes: 0, conVotes: 0, history: []
        }));

        let optTopic = "", proMem = "", conMem = "", round = 0, isRunning = false;
        let proReplies = 0, conReplies = 0;
        let prevProRate = 50;
        let startTime = null;
        let isEnding = false;

        window.onload = () => {
            const arena = document.getElementById('juryArena');
            jurorData.forEach((j, i) => {
                const div = document.createElement('div');
                div.className = `juror row-${j.row}`; div.id = `j-${i}`; div.style.left = j.initialLeft;
                div.innerHTML = `<div class="reason-bubble" id="b-${i}"></div><span class="juror-emoji">${j.emoji}</span><div class="juror-label">${j.name}</div>`;
                div.onclick = () => showJurorDetail(i);
                arena.appendChild(div);
            });
            initDraggable();
            typeEffect('helpContent', "## 操作流程\n1. 輸入想探討的主題並點擊分析。\n2. 系統會自動區分正反方。分析完成後點擊 **正式開戰**。\n3. 最新加入：職人會顯示**綜合整體看法**，且**歷史軌跡倒序排列** (最新的在最上面)。", 10);
        };

        async function handleAction() {
            const t = document.getElementById('topicInput').value;
            if (!t) return;
            toggleGlobal(true, "AI 分析中...");
            const res = await callAI(`請分析使用者輸入的主題：「${t}」。
請用大眾看得懂的語言，明確給出：
1. 【正方】立場標題與核心（支持該主題）
2. 【反方】立場標題與核心（質疑/反對該主題）
3. 議題解析對照表格（若有對立請用 $\\leftrightarrow$ 符號）。`, "專業且平易近人的議題分析師");
            optTopic = t;
            document.getElementById('confirmModal').style.display = 'flex';
            toggleGlobal(false);
            await typeEffect('confirmContent', res, 8, () => {
                document.getElementById('confirmFooter').style.display = 'flex';
            });
        }

        async function startBattle() {
            document.getElementById('confirmModal').style.display = 'none';
            document.getElementById('btnInit').style.display = 'none';
            document.getElementById('btnEnd').style.display = 'inline-block';
            isRunning = true;
            startTime = new Date();
            debateLoop();
        }

        function requestStop() {
            isEnding = true;
            document.getElementById('btnEnd').innerText = "正在完成最後一輪收尾...";
            document.getElementById('btnEnd').style.background = "#555";
            document.getElementById('btnEnd').disabled = true;
        }

        function showThinking(containerId, isSide) {
            const container = document.getElementById(containerId);
            const box = document.createElement('div');
            box.className = 'thinking-indicator';
            box.id = 'thinking-' + containerId;
            box.innerHTML = `<span>AI ${isSide ? '辯論家' : '審判長'}正在思考論點</span> <div class="dot-flashing" style="margin-left:20px;"></div>`;
            container.prepend(box);
            container.scrollTop = 0;
        }
        function hideThinking(containerId) {
            const box = document.getElementById('thinking-' + containerId);
            if (box) box.remove();
        }

        async function debateLoop() {
            if (!isRunning) return;
            round++;

            // --- 正方回合 ---
            showThinking('proLog', true);
            const pRaw = await callAI(`目前辯論的主題是：「${optTopic}」\n目前是第 ${round} 輪。
你是本場辯論的【正方】。請用「通俗易懂的白話文」發言。
【強制格式】：<15字以內的標題>\n===\n<論述內容>
歷史發言：${proMem}`, "通俗易懂的王牌辯論家");
            hideThinking('proLog');

            let pParts = pRaw.split("===");
            let pTitle = "正方", pContent = pRaw;
            if (pParts.length > 1 && pParts[0].length < 40 && !pParts[0].includes("\n\n")) {
                pTitle = pParts[0].replace(/\*/g, '').trim();
                pContent = pParts.slice(1).join("===").trim();
            }
            document.getElementById('proTitleText').innerText = "👼 " + pTitle;
            proReplies++; document.getElementById('proCount').innerText = `發言: ${proReplies} 次`;
            await typeEffect('proLog', pContent, 10);
            proMem += pContent;

            // --- 反方回合 ---
            showThinking('conLog', true);
            const cRaw = await callAI(`目前辯論的主題是：「${optTopic}」\n目前是第 ${round} 輪。
正方剛說：「${pContent.substring(0, 200)}...」
你是本場辯論的【反方】。請針對漏洞用「白話文」犀利反駁。
【強制格式】：<15字以內的標題>\n===\n<反駁內容>
歷史發言：${conMem}`, "通俗易懂的王牌辯論家");
            hideThinking('conLog');

            let cParts = cRaw.split("===");
            let cTitle = "反方", cContent = cRaw;
            if (cParts.length > 1 && cParts[0].length < 40 && !cParts[0].includes("\n\n")) {
                cTitle = cParts[0].replace(/\*/g, '').trim();
                cContent = cParts.slice(1).join("===").trim();
            }
            document.getElementById('conTitleText').innerText = "👿 " + cTitle;
            conReplies++; document.getElementById('conCount').innerText = `發言: ${conReplies} 次`;
            await typeEffect('conLog', cContent, 10);
            conMem += cContent;

            // --- 51人職業評判 ---
            document.getElementById('juryThinking').style.display = 'flex';
            const v = jurorData.map((j, i) => callAI(`辯論主題：「${optTopic}」
本輪正方論點：「${pContent.substring(0, 100)}...」
本輪反方論點：「${cContent.substring(0, 100)}...」
你是一名【${j.name}】。請用你的「職業視角」嚴格審視雙方。
請以以下格式回覆 (用 === 分隔，務必簡短)：
支持正方 或是 支持反方 === <結合職業特性的一句話判決理由(15字內)> === <對正方邏輯的評價(15字內)> === <對反方邏輯的評價(15字內)> === <結合前幾輪，你目前的整體看法與總結(30字內)>`, "專業且嚴格的評審").then(res => {

                const parts = res.split("===");
                const verdict = parts[0].trim();
                const reason = (parts[1] || "我覺得有道理").trim();
                const proEval = (parts[2] || "無意見").trim();
                const conEval = (parts[3] || "無意見").trim();
                const overall = (parts[4] || "持續觀察中").trim();
                const isP = verdict.includes("正方") || verdict.includes("天使");

                j.lastVerdict = isP ? "正方" : "反方";
                j.lastReason = reason;
                j.lastProEval = proEval;
                j.lastConEval = conEval;
                j.lastOverall = overall;

                j.history.push({
                    round,
                    verdict: j.lastVerdict,
                    reason: reason,
                    proEval: proEval,
                    conEval: conEval,
                    overall: overall
                });

                if (isP) j.proVotes++; else j.conVotes++;

                const bubble = document.getElementById(`b-${i}`);
                bubble.innerText = reason;
                bubble.style.opacity = "1";

                setTimeout(() => {
                    bubble.style.opacity = "0";
                    document.getElementById(`j-${i}`).style.left = (isP ? Math.random() * 30 + 5 : Math.random() * 30 + 65) + "%";
                    document.getElementById(`e-${i}`).innerText = isP ? '😇' : '😈';
                }, 4000);
            }));

            await Promise.all(v);

            setTimeout(() => {
                document.getElementById('juryThinking').style.display = 'none';
                updateSupport();

                if (isEnding) {
                    finalizeReport();
                } else if (isRunning) {
                    setTimeout(debateLoop, 3000);
                }
            }, 4500);
        }

        async function typeEffect(id, text, speed, cb) {
            const container = document.getElementById(id);
            const isWindow = id.includes('Content');
            const box = isWindow ? container : document.createElement('div');
            if (!isWindow) { box.className = 'msg-box'; container.prepend(box); }
            else box.innerHTML = "";

            const fullHtml = marked.parse(text);
            const tempDiv = document.createElement('div');
            tempDiv.innerHTML = fullHtml;

            const nodes = Array.from(tempDiv.childNodes);
            for (let node of nodes) {
                const clone = node.cloneNode(true);
                box.appendChild(clone);
                renderMathInElement(box, { delimiters: [{ left: '$$', right: '$$', display: true }, { left: '$', right: '$', display: false }], throwOnError: false });
                await new Promise(r => setTimeout(r, speed * 15));
                if (!isWindow) container.scrollTop = 0;
            }
            if (cb) cb();
        }

        function updateSupport() {
            let totalPro = jurorData.reduce((acc, curr) => acc + (curr.lastVerdict === "正方" ? 1 : 0), 0);
            let currentProRate = Math.round((totalPro / 51) * 100);

            let delta = currentProRate - prevProRate;
            let deltaHtml = "";
            if (delta > 0) deltaHtml = `<span class="rate-delta delta-up">(▲ +${delta}%)</span>`;
            else if (delta < 0) deltaHtml = `<span class="rate-delta delta-down">(▼ ${delta}%)</span>`;
            else deltaHtml = `<span class="rate-delta" style="color:#888;">(-)</span>`;

            document.getElementById('proBar').style.width = currentProRate + "%";
            document.getElementById('proBar').innerHTML = `正方 ${currentProRate}% ${deltaHtml}`;
            document.getElementById('conBar').style.width = (100 - currentProRate) + "%";
            document.getElementById('conBar').innerHTML = `反方 ${100 - currentProRate}%`;

            prevProRate = currentProRate;
        }

        function showJurorDetail(idx) {
            const j = jurorData[idx];
            if (j.history.length === 0) {
                alert(`${j.name} 正在等待第一輪辯論結束...`);
                return;
            }
            const total = j.proVotes + j.conVotes;
            const pPct = total > 0 ? Math.round((j.proVotes / total) * 100) : 50;

            document.getElementById('detailTitle').innerText = `【${j.name}】的專業觀點與合理性點評`;

            let historyHtml = [...j.history].reverse().map(h => `
                <div style="margin-bottom: 15px; padding-bottom: 10px; border-bottom: 1px dashed #555;">
                    <strong style="color:var(--accent);">[第 ${h.round} 輪] 判決：偏向${h.verdict}</strong><br>
                    <span style="color:#ddd; font-style:italic;">「${h.reason}」</span><br>
                    <ul style="margin: 5px 0 0 0; padding-left: 20px; font-size:12px; color:#bbb;">
                        <li><b>對正方邏輯的評價：</b>${h.proEval}</li>
                        <li><b>對反方邏輯的評價：</b>${h.conEval}</li>
                        <li><b style="color:#00d2ff;">當下的整體看法：</b>${h.overall}</li>
                    </ul>
                </div>
            `).join('');

            document.getElementById('detailContent').innerHTML = `
                <div style="background:rgba(255,215,0,0.15); padding:15px; border:1px solid var(--accent); border-radius:10px; margin-bottom:15px; line-height: 1.6;">
                    <b>累積傾向：</b> 正方 ${pPct}% / 反方 ${100 - pPct}% <br>
                    <b style="color:var(--accent);">最新職業判決：</b> ${j.lastReason}<br>
                    <b>正方合理性：</b> ${j.lastProEval}<br>
                    <b>反方合理性：</b> ${j.lastConEval}<br>
                    <hr style="border-color:#444; margin: 8px 0;">
                    <b style="color:#00d2ff;">截至第 ${j.history.length} 輪的整體看法：</b> ${j.lastOverall}
                </div>
                <b>歷史評判軌跡 (最新至最舊)：</b><hr style="border-color:#444;">
                <div style="font-size:13px; line-height:1.5;">
                    ${historyHtml}
                </div>
            `;
            document.getElementById('jurorDetailModal').style.display = 'flex';
        }

        async function finalizeReport() {
            isRunning = false;
            let endTime = new Date();
            let durationSeconds = Math.floor((endTime - startTime) / 1000);
            let mins = Math.floor(durationSeconds / 60);
            let secs = durationSeconds % 60;

            toggleGlobal(true, "準備彙整報告...");

            jurorData.forEach((j, i) => {
                document.getElementById(`j-${i}`).style.left = j.initialLeft;
                document.getElementById(`e-${i}`).innerText = jobs[i].e;
            });

            // ==========================================
            // [新增] 在這裡加入支持統計 (正方 N 次 / 反方 N 次)
            // ==========================================
            let reportMD = `
## 🎯 辯論主題：${optTopic}
**總耗時：** ${mins} 分 ${secs} 秒  |  **總回合數：** ${round} 回合  |  **最終民意：** 正方 ${prevProRate}% vs 反方 ${100 - prevProRate}%

---
### 👥 51 位職人最終判決與邏輯點評

| 職業 | 最終立場 | 支持統計 | 職業判決理由 | 最終整體看法 |
|:---|:---|:---|:---|:---|
`;
            let sortedJurors = [...jurorData].sort((a, b) => a.lastVerdict.localeCompare(b.lastVerdict));

            for (let i = 0; i < sortedJurors.length; i++) {
                let j = sortedJurors[i];
                let vColor = j.lastVerdict === "正方" ? "**正方**" : "反方";
                // 將 j.proVotes 與 j.conVotes 加入報表
                reportMD += `| ${j.emoji} ${j.name} | ${vColor} | 正方 ${j.proVotes} 次<br>反方 ${j.conVotes} 次 | ${j.lastReason} | ${j.history[j.history.length - 1]?.overall || "無"} |\n`;

                document.getElementById('overlayText').innerText = `正在彙整結案報告... 處理進度：${i + 1} / 51 位職人`;
                await new Promise(r => setTimeout(r, 40));
            }

            document.getElementById('overlayText').innerText = "報告生成中，即將呈現...";
            await new Promise(r => setTimeout(r, 500));

            reportMD += `\n---\n### 💡 大會總結\n本場辯論歷經 ${round} 次攻防，正方共發言 ${proReplies} 次，反方發言 ${conReplies} 次。所有職人皆已從自身專業角度完成了對雙方邏輯合理性的驗證。`;

            document.getElementById('reportFrame').innerHTML = marked.parse(reportMD);
            toggleGlobal(false);
            document.getElementById('reportModal').style.display = 'flex';
        }

        function toggleGlobal(s, t = "") { document.getElementById('globalOverlay').style.display = s ? 'flex' : 'none'; document.getElementById('overlayText').innerText = t; }
        function callAI(p, s) { return new Promise((res, rej) => PageMethods.CallAI(p, s, res, (err) => rej(err))); }
        function closeConfirm() { document.getElementById('confirmModal').style.display = 'none'; }
        function closeHelp() { document.getElementById('helpModal').style.display = 'none'; }
        function initDraggable() {
            const modals = ['confirmModal', 'jurorDetailModal', 'reportModal', 'helpModal'];
            modals.forEach(id => {
                const m = document.getElementById(id);
                const h = m.querySelector('.window-header');
                if (!h) return;
                let d = false, ox, oy;
                h.onmousedown = (e) => { d = true; ox = m.offsetLeft - e.clientX; oy = m.offsetTop - e.clientY; };
                document.onmousemove = (e) => { if (!d) return; m.style.left = (e.clientX + ox) + 'px'; m.style.top = (e.clientY + oy) + 'px'; m.style.transform = 'none'; };
                document.onmouseup = () => d = false;
            });
        }
    </script>
</body>
</html>
