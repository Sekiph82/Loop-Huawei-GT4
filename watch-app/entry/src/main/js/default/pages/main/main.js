import bridge from '../../common/bridge.js';
import vibrator from '@system.vibrator';

// Dexcom G7 value from the iPhone (G7Feature, via Dexcom Share). Read-only display; alarms stay in the Dexcom app.
var ARROWS = ['', '⇈', '↑', '↗', '→', '↘', '↓', '⇊', '?', '-'];
var LOW = 70;
var HIGH = 180;
var VIBRATE_LOW = 70;
var VIBRATE_HIGH = 250;
var TICK = 30000;
var STALE = 15 * 60;

var timer = null;
var readingAt = 0;    // ms, phone-reported time of the shown reading
var askedAt = 0;
var vibratedFor = 0;

export default {
    data: {
        value: '--',
        arrow: '',
        color: '#FFFFFF',
        deltaText: '',
        ageText: 'Bekleniyor',
        status: '',
        flip: true,
        history: []
    },
    onInit() {
        var that = this;
        bridge.listen(function (message) {
            that.receive(message);
        });
        bridge.start(function (problem) {
            if (problem) {
                that.status = 'Bağlantı: ' + problem;
            }
        });
        this.ask();
        timer = setInterval(function () {
            that.tick();
        }, TICK);
    },
    onDestroy() {
        if (timer) {
            clearInterval(timer);
            timer = null;
        }
        bridge.listen(null);
    },
    refresh() {
        this.ask();
    },
    tick() {
        this.showAge();
        if (Date.now() - askedAt >= 60000) {
            this.ask();
        }
    },
    ask() {
        var that = this;
        askedAt = Date.now();
        bridge.send({ t: 'g' }, function (ok) {
            if (!ok) {
                that.status = 'iPhone uygulaması açık mı?';
            }
        });
    },
    receive(message) {
        if (message.t === 'e') {
            this.status = message.s || 'Hata';
            return;
        }
        if (message.t !== 'g') {
            return;
        }
        var v = message.v;
        readingAt = Date.now() - (message.a || 0) * 1000;
        this.status = '';
        this.value = String(v);
        this.arrow = ARROWS[message.tr] || '';
        this.color = v < LOW ? '#FF4040' : (v > HIGH ? '#FFB020' : '#33CC66');
        this.deltaText = typeof message.d === 'number' ? (message.d > 0 ? '+' : '') + message.d + ' mg/dL' : 'mg/dL';
        this.history = message.h || [];
        this.showAge();
        this.drawGraph();
        // One vibration per reading, only while the app is open
        if ((v < VIBRATE_LOW || v >= VIBRATE_HIGH) && Math.abs(readingAt - vibratedFor) > 60000) {
            vibratedFor = readingAt;
            vibrator.vibrate({ mode: 'long' });
        }
    },
    showAge() {
        if (!readingAt) {
            return;
        }
        var seconds = Math.floor((Date.now() - readingAt) / 1000);
        var minutes = Math.floor(seconds / 60);
        this.ageText = minutes < 1 ? 'Şimdi' : minutes + ' dk önce';
        if (seconds > STALE) {
            this.value = '--';
            this.arrow = '';
            this.color = '#AAAAAA';
        }
    },
    // The lite canvas has no clearRect: swap between two canvases and draw on the fresh one
    drawGraph() {
        var that = this;
        this.flip = !this.flip;
        setTimeout(function () {
            var canvas = that.flip ? that.$refs.c1 : that.$refs.c2;
            if (!canvas) {
                return;
            }
            var ctx = canvas.getContext('2d');
            var w = 330;
            var h = 110;
            var top = 300;
            var bottom = 40;
            function y(v) {
                var c = Math.max(bottom, Math.min(top, v));
                return Math.round(h - (c - bottom) * h / (top - bottom));
            }
            ctx.fillStyle = '#333333';
            ctx.fillRect(0, y(HIGH), w, 2);
            ctx.fillRect(0, y(LOW), w, 2);
            var list = that.history;
            var step = w / 37;
            for (var i = 0; i < list.length; i++) {
                var v = list[i];
                ctx.fillStyle = v < LOW ? '#FF4040' : (v > HIGH ? '#FFB020' : '#33CC66');
                ctx.fillRect(Math.round(w - (list.length - i) * step), y(v) - 3, 6, 6);
            }
        }, 60);
    }
};
