import QtQuick
import org.kde.plasma.private.mpris as Mpris

QtObject {
    id: ctrl

    required property var mprisModel

    readonly property var player: mprisModel ? mprisModel.currentPlayer : null
    readonly property bool hasPlayer: player !== null && player !== undefined
    readonly property bool isPlaying: hasPlayer && player.playbackStatus === Mpris.PlaybackStatus.Playing
    readonly property string trackTitle: hasPlayer ? (player.track || "") : ""
    readonly property string trackArtist: hasPlayer ? (player.artist || "") : ""
    readonly property string trackAlbum: hasPlayer ? (player.album || "") : ""
    readonly property string trackArt: hasPlayer ? (player.artUrl || "") : ""
    readonly property string playerIdentity: hasPlayer ? (player.identity || "Medya") : ""
    readonly property real rawTrackLength: hasPlayer ? Number(player.length || 0) : 0
    readonly property bool isLiveStream: rawTrackLength >= 86400000000
    readonly property real trackLength: (rawTrackLength > 0 && !isLiveStream) ? rawTrackLength : 0
    readonly property real playbackRate: (hasPlayer && player.rate > 0) ? Number(player.rate) : 1.0

    property bool activeConsumers: false
    property bool seeking: false
    property real basePositionUsec: 0
    property double baseWallTimeMs: Date.now()
    property real displayPosition: 0

    // Lyrics state
    property bool lyricsRequested: false
    property bool lyricsLoading: false
    property string lyricsStatus: ""
    property string lastLyricsKey: ""
    property var lyricCandidates: []
    property int candidateIndex: 0
    property var syncedLines: []
    property string plainLyrics: ""
    property int activeLyricIndex: -1
    property real lyricOffsetSec: 0.0

    function formatTime(usec) {
        if (!usec || usec <= 0) return "0:00";
        const totalSec = Math.floor(usec / 1000000);
        const mins = Math.floor(totalSec / 60);
        const secs = totalSec % 60;
        return mins + ":" + (secs < 10 ? "0" + secs : secs);
    }

    function syncPositionFromPlayer() {
        if (!player || seeking) return;
        const p = Number(player.position || 0);
        basePositionUsec = p;
        baseWallTimeMs = Date.now();
        displayPosition = p;
        updateActiveLyric();
    }

    function requestFreshPosition() {
        if (!player) return;
        syncPositionFromPlayer();
        player.updatePosition();
    }

    function seekToUsec(usec) {
        if (!player || !player.canSeek) return;
        const clamped = Math.max(0, trackLength > 0 ? Math.min(trackLength, usec) : usec);
        player.position = clamped;
        basePositionUsec = clamped;
        baseWallTimeMs = Date.now();
        displayPosition = clamped;
        updateActiveLyric();
    }

    function tickPosition() {
        if (!hasPlayer || seeking) return;
        if (isPlaying) {
            const elapsedMs = Date.now() - baseWallTimeMs;
            let est = basePositionUsec + elapsedMs * 1000.0 * playbackRate;
            if (trackLength > 0 && est > trackLength) est = trackLength;
            if (est < 0) est = 0;
            displayPosition = est;
        } else {
            displayPosition = basePositionUsec;
        }
        updateActiveLyric();
    }

    function cleanQueryText(raw) {
        if (!raw) return "";
        return raw
            .replace(/\s*[-–—|]\s*(?:YouTube(?:\s+Music)?|SoundCloud|Spotify|Vimeo|Dailymotion)\s*$/i, "")
            .replace(/\s*[\(\[【](?:off?ic(?:i)?al|lyric|sözler|klip|video|audio|hd|4k|hq|mv|remaster|live|canlı|orijinal|full|prod\.?|feat\.?|ft\.?|\d{4})[^\)\]】]*[\)\]】]/gi, "")
            .replace(/\s*\|\s*.*$/, "")
            .replace(/#\S+/g, "")
            .replace(/\s+/g, " ")
            .trim();
    }

    function stripAllBrackets(raw) {
        if (!raw) return "";
        return cleanQueryText(raw)
            .replace(/\s*[\(\[【][^\)\]】]*[\)\]】]/g, "")
            .replace(/\s+/g, " ")
            .trim();
    }

    function parseSyncedLrc(lrcText) {
        const result = [];
        const lines = lrcText.split(/\r?\n/);
        const tagRe = /\[(\d{1,2}):(\d{2})(?:\.(\d{1,3}))?\]/g;
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i];
            const times = [];
            let m;
            tagRe.lastIndex = 0;
            while ((m = tagRe.exec(line)) !== null) {
                const min = parseInt(m[1], 10);
                const sec = parseInt(m[2], 10);
                let frac = 0;
                if (m[3]) {
                    frac = parseInt(m[3], 10) / Math.pow(10, m[3].length);
                }
                times.push(min * 60 + sec + frac);
            }
            const txt = line.replace(tagRe, "").trim();
            if (times.length > 0 && txt.length > 0) {
                for (let j = 0; j < times.length; j++) {
                    result.push({ timeSec: times[j], text: txt });
                }
            }
        }
        result.sort((a, b) => a.timeSec - b.timeSec);
        return result;
    }

    function updateActiveLyric() {
        if (!syncedLines || syncedLines.length === 0) {
            if (activeLyricIndex !== -1) activeLyricIndex = -1;
            return;
        }
        const curSec = (displayPosition / 1000000.0) + lyricOffsetSec;
        let idx = -1;
        for (let i = 0; i < syncedLines.length; i++) {
            if (syncedLines[i].timeSec <= curSec + 0.18) {
                idx = i;
            } else {
                break;
            }
        }
        if (idx !== activeLyricIndex) {
            activeLyricIndex = idx;
        }
    }

    function nudgeOffset(deltaSec) {
        lyricOffsetSec = Math.round((lyricOffsetSec + deltaSec) * 10) / 10;
    }

    function alignToLine(lineTimeSec) {
        if (!hasPlayer) return;
        const curSec = displayPosition / 1000000.0;
        lyricOffsetSec = Math.round((lineTimeSec - curSec) * 10) / 10;
        updateActiveLyric();
    }

    function collectLyricCandidates(items) {
        if (!Array.isArray(items) || items.length === 0) return [];
        const targetDur = trackLength > 0 ? (trackLength / 1000000.0) : -1;
        const synced = items.filter(it => it.syncedLyrics && it.syncedLyrics.trim().length > 0);
        const plain = items.filter(it => (!it.syncedLyrics || it.syncedLyrics.trim().length === 0) && it.plainLyrics && it.plainLyrics.trim().length > 0);
        if (targetDur > 0) {
            synced.sort((a, b) => Math.abs((a.duration || 0) - targetDur) - Math.abs((b.duration || 0) - targetDur));
            plain.sort((a, b) => Math.abs((a.duration || 0) - targetDur) - Math.abs((b.duration || 0) - targetDur));
        }
        // Deduplicate identical syncedLyrics/plainLyrics payloads so every option is genuinely distinct
        const seen = {};
        const merged = [];
        const all = synced.concat(plain);
        for (let i = 0; i < all.length; i++) {
            const key = (all[i].syncedLyrics || all[i].plainLyrics || "").trim().slice(0, 120);
            if (!seen[key]) {
                seen[key] = true;
                merged.push(all[i]);
            }
        }
        return merged;
    }

    function applyCandidate(idx) {
        if (!lyricCandidates || lyricCandidates.length === 0) return;
        const safeIdx = ((idx % lyricCandidates.length) + lyricCandidates.length) % lyricCandidates.length;
        candidateIndex = safeIdx;
        lyricOffsetSec = 0.0;
        const best = lyricCandidates[safeIdx];
        if (best.syncedLyrics && best.syncedLyrics.trim().length > 0) {
            syncedLines = parseSyncedLrc(best.syncedLyrics);
            plainLyrics = "";
            lyricsStatus = "";
            requestFreshPosition();
        } else {
            syncedLines = [];
            plainLyrics = (best.plainLyrics || "").trim();
            lyricsStatus = "";
        }
    }

    function nextCandidate() {
        applyCandidate(candidateIndex + 1);
    }

    function prevCandidate() {
        applyCandidate(candidateIndex - 1);
    }

    function runLyricsQueue(queries, idx, requestKey) {
        if (requestKey !== lastLyricsKey) return;
        if (idx >= queries.length) {
            lyricsLoading = false;
            lyricsStatus = "Bu parça için şarkı sözü bulunamadı.";
            return;
        }
        const q = queries[idx];
        const xhr = new XMLHttpRequest();
        const url = "https://lrclib.net/api/search?q=" + encodeURIComponent(q);
        xhr.open("GET", url, true);
        xhr.setRequestHeader("User-Agent", "KDE-Glass-Visualizer/1.0");
        xhr.onreadystatechange = function() {
            if (xhr.readyState !== XMLHttpRequest.DONE) return;
            if (requestKey !== lastLyricsKey) return;
            if (xhr.status === 200) {
                try {
                    const items = JSON.parse(xhr.responseText);
                    const cands = collectLyricCandidates(items);
                    if (cands.length > 0) {
                        lyricsLoading = false;
                        lyricCandidates = cands;
                        applyCandidate(0);
                        return;
                    }
                } catch (e) {}
            }
            runLyricsQueue(queries, idx + 1, requestKey);
        };
        xhr.send();
    }

    function fetchLyrics(force) {
        if (!lyricsRequested) return;
        const cleanTitle = cleanQueryText(trackTitle);
        const cleanArtist = cleanQueryText(trackArtist);
        const key = cleanArtist + "||" + cleanTitle;
        if (!cleanTitle) {
            lyricCandidates = [];
            candidateIndex = 0;
            syncedLines = [];
            plainLyrics = "";
            lyricsStatus = "Çalan şarkı bilgisi yok.";
            lastLyricsKey = "";
            return;
        }
        if (!force && key === lastLyricsKey) {
            requestFreshPosition();
            return;
        }
        lastLyricsKey = key;
        lyricCandidates = [];
        candidateIndex = 0;
        lyricOffsetSec = 0.0;
        syncedLines = [];
        plainLyrics = "";
        activeLyricIndex = -1;
        lyricsLoading = true;
        lyricsStatus = "Şarkı sözleri aranıyor…";

        const queries = [];
        function addQ(val) {
            const v = (val || "").trim();
            if (v.length >= 2 && queries.indexOf(v) === -1) queries.push(v);
        }

        const bareTitle = stripAllBrackets(trackTitle);
        const bareArtist = stripAllBrackets(trackArtist);

        if (cleanArtist && !cleanTitle.toLowerCase().includes(cleanArtist.toLowerCase())) {
            addQ(cleanArtist + " " + cleanTitle);
        }
        addQ(cleanTitle);
        if (bareTitle !== cleanTitle) {
            if (bareArtist && !bareTitle.toLowerCase().includes(bareArtist.toLowerCase())) {
                addQ(bareArtist + " " + bareTitle);
            }
            addQ(bareTitle);
        }
        // Handle "Artist - Song" (with any dash variant)
        const dashSplit = bareTitle.split(/\s+[-–—]\s+/);
        if (dashSplit.length >= 2) {
            addQ(dashSplit[0].trim() + " " + dashSplit[1].trim());
            addQ(dashSplit[1].trim());
        }
        runLyricsQueue(queries, 0, key);
    }

    onTrackTitleChanged: {
        requestFreshPosition();
        if (lyricsRequested) fetchLyrics(false);
    }
    onTrackArtistChanged: {
        if (lyricsRequested) fetchLyrics(false);
    }
    onPlayerChanged: {
        requestFreshPosition();
        if (lyricsRequested) fetchLyrics(false);
    }
    onIsPlayingChanged: {
        requestFreshPosition();
    }
    onLyricsRequestedChanged: {
        if (lyricsRequested) {
            requestFreshPosition();
            fetchLyrics(false);
        }
    }
    onLyricOffsetSecChanged: updateActiveLyric()

    property var _conn: Connections {
        target: ctrl.player
        function onPositionChanged() {
            ctrl.syncPositionFromPlayer();
        }
        function onPlaybackStatusChanged() {
            ctrl.requestFreshPosition();
        }
    }

    // High-frequency 100ms smooth interpolation timer
    property var _smoothTimer: Timer {
        interval: 100
        running: ctrl.activeConsumers && ctrl.isPlaying && !ctrl.seeking
        repeat: true
        onTriggered: ctrl.tickPosition()
    }

    // Periodic 1.5s D-Bus ground-truth position resync (catches browser seeks/buffering)
    property var _resyncTimer: Timer {
        interval: 1500
        running: ctrl.activeConsumers && ctrl.hasPlayer && !ctrl.seeking
        repeat: true
        onTriggered: {
            if (ctrl.player) ctrl.player.updatePosition();
        }
    }
}
