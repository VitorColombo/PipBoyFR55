import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;
import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Weather;
import Toybox.Time;
import Toybox.Time.Gregorian;

class WppGarminTestView extends WatchUi.WatchFace {

    var isAwake = true;

    function initialize() {
        WatchFace.initialize();
    }

    function onLayout(dc as Dc) as Void {
        setLayout(Rez.Layouts.WatchFace(dc));
    }

    function onExitSleep() {
        isAwake = true;
        WatchUi.requestUpdate();
    }

    function onEnterSleep() {
        isAwake = false;
        WatchUi.requestUpdate();
    }

    function onUpdate(dc as Dc) as Void {
        
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();

        // --- DESENHO DO HUD ---
        dc.setColor(Graphics.COLOR_GREEN, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(1);

        var w = dc.getWidth();
        
        // Linhas verticais do cabeçalho
        dc.drawLine(78, 15, 78, 55);  
        dc.drawLine(130, 15, 130, 55); 
        // Linha horizontal
        dc.drawLine(10, 55, w - 10, 55);

        // Barra de HP
        dc.drawRectangle(40, 172, 128, 20);
        
        // ================== NOVAS LÓGICAS ==================

        // 1. ESQUERDA: BATERIA (PWR)
        var stats = System.getSystemStats();
        var battery = stats.battery;
        var battString = battery.format("%d") + "%";

        // 2. CENTRO: PASSOS (STEPS)
        var activityInfo = ActivityMonitor.getInfo();
        var steps = (activityInfo != null) ? activityInfo.steps : 0;
        var stepsString = steps.toString();

        // 3. DIREITA: CALORIAS (RADS)
        var calories = (activityInfo != null) ? activityInfo.calories : 0;
        var kcalString = calories.toString();

        // 4. TEMPERATURA (Lateral)
        var tempString = "--";
        var weather = Weather.getCurrentConditions();
        if (weather != null && weather.temperature != null) {
            tempString = weather.temperature.format("%d") + "°";
        }

// 5. DATA (Lateral) - EM PORTUGUÊS
        var now = Time.now();
        // Mudamos para FORMAT_SHORT para pegar o número do dia (1=Domingo, 2=Segunda...)
        var date = Gregorian.info(now, Time.FORMAT_SHORT); 

        // Lista manual de dias em PT-BR
        var diasSemana = ["DOM", "SEG", "TER", "QUA", "QUI", "SEX", "SAB"];
        
        // O Garmin retorna 1 para Domingo, mas o array começa no índice 0.
        // Então fazemos (dia - 1) para pegar o texto certo.
        var diaPtBr = diasSemana[date.day_of_week - 1];

        // Formata: "QUA 23"
        var dateString = Lang.format("$1$ $2$", [diaPtBr, date.day]);
        // 6. HORA
        var clockTime = System.getClockTime();
        var hours = clockTime.hour;
        if (!System.getDeviceSettings().is24Hour) {
            if (hours > 12) { hours = hours - 12; }
            if (hours == 0) { hours = 12; }
        }
        var hoursString = hours.format("%02d");
        var minutesString = clockTime.min.format("%02d");

        // 7. HP (Heart Rate)
        var info = Activity.getActivityInfo();
        var hr = (info has :currentHeartRate && info.currentHeartRate != null) ? info.currentHeartRate : "--";
        var hpString = "HP " + hr + "/190"; 
        
        if (hr instanceof Number) {
            var maxHp = 190.0; 
            var pct = hr / maxHp;
            if (pct > 1) { pct = 1; }
            dc.fillRectangle(42, 174, 124 * pct, 16);
        }

        // ================== ATUALIZAÇÃO ==================

        // Topo
        updateLabel("ValLeft", battString);   // Bateria
        updateLabel("ValCenter", stepsString); // Passos
        updateLabel("ValRight", kcalString);  // Calorias

        // Lateral
        updateLabel("ValTemp", tempString);
        updateLabel("ValDate", dateString);

        // Centro
        updateLabel("HoursLabel", hoursString);
        updateLabel("MinutesLabel", minutesString);
        updateLabel("HeartRateLabel", hpString);

        // Animação
        var vaultDrawable = View.findDrawableById("VaultBoyDrawable");
        if (vaultDrawable != null && isAwake && vaultDrawable has :nextFrame) {
             (vaultDrawable as BitmapIconDrawable).nextFrame();
        }

        View.onUpdate(dc);
    }

    function updateLabel(id as String, text as String) as Void {
        var label = View.findDrawableById(id) as Text;
        if (label != null) {
            label.setText(text);
        }
    }
}