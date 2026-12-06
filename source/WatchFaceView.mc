// WatchFaceView.mc — lays out and draws the SimpleGlance face.
// Created by WatchFaceApp. Draws, top to bottom: battery arc, date, large
// two-tone time with the optional heart-rate panel (left) and notification
// panel (right), and the bottom data row.
// Watch readings come from FaceData.mc, calculations and text formatting from
// FaceFormat.mc, settings rules from SettingsRules.mc and the panel icons from
// FaceIcons.mc; this file holds the layout and draws.

import Toybox.ActivityMonitor;
import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

//! The watch face view: reads settings, sensors and activity data, and draws
//! the whole face on every update (once a minute in normal use).
//! All calls arrive on the watch's single UI thread.
class WatchFaceView extends WatchUi.WatchFace {

    // MARK: - Layout constants (positions on the 260 px design, see FaceFormat.scaled)

    //! Date row centre y.
    private const DATE_Y        = 43;
    //! Time digits and side panels centre y (just below the screen middle,
    //! leaving room for the date and arc above).
    private const TIME_Y        = 135;
    //! Bottom data row centre y.
    private const BAR_Y         = 228;
    //! Distance from each screen edge to a side panel's centre.
    private const PANEL_INSET   = 30;

    // Sizes below are not scaled: they are tied to the fixed-size digit font.
    //! Gap between hour and minute digits that holds the colon dots.
    private const COLON_GAP     = 12;
    //! Colon dot offset above/below TIME_Y; ±20 puts the dots at roughly
    //! one-third and two-thirds of the 145 px digit height.
    private const COLON_DY      = 20;
    //! Colon dot radius.
    private const COLON_R       = 7;
    //! Side panel width: wide enough for a 3-digit value in FONT_SMALL.
    private const PANEL_W       = 34;
    //! Side panel height: tall enough for the icon plus the value.
    private const PANEL_H       = 52;
    //! Side panel corner radius.
    private const PANEL_RC      = 5;
    //! How far the icon reaches below the panel's top edge; the value is
    //! centred in the space beneath it.
    private const ICON_DEPTH    = 9;
    //! Battery arc pen width.
    private const ARC_PEN       = 9;
    //! Arc inset from the screen edge; keeps the 9 px pen fully on screen.
    private const ARC_INSET     = 7;
    //! Arc label offset below the arc's top, just inside the arc at 12 o'clock.
    private const ARC_LABEL_DY  = 15;

    // MARK: - State

    //! Screen width in pixels; set in onLayout(). Default matches the fenix 6.
    private var _screenWidth as Number = 260;
    //! Horizontal screen centre in pixels; set in onLayout().
    private var _centerX     as Number = 130;
    //! Vertical screen centre in pixels; set in onLayout().
    private var _centerY     as Number = 130;
    //! DATE_Y scaled to this screen; set in onLayout().
    private var _dateY       as Number = DATE_Y;
    //! TIME_Y scaled to this screen; set in onLayout().
    private var _timeY       as Number = TIME_Y;
    //! BAR_Y scaled to this screen; set in onLayout().
    private var _barY        as Number = BAR_Y;
    //! PANEL_INSET scaled to this screen; set in onLayout().
    private var _panelInset  as Number = PANEL_INSET;
    //! Custom time-digit font (white glyphs, tinted by setColor at draw time).
    //! Loaded once in onLayout() because loading a font every frame is slow
    //! and costs battery. Null only before the first onLayout().
    private var _font        as Graphics.FontReference or Null = null;

    // Cached settings — updated in onShow() and onSettingsChanged() only,
    // so onUpdate() never reads storage (cheaper on battery).
    //! Background colour, 0xRRGGBB.
    private var _bgColor    as Number  = SettingsRules.DEFAULT_BG_COLOR;
    //! Hour digits colour, 0xRRGGBB.
    private var _hourColor  as Number  = SettingsRules.DEFAULT_HOUR_COLOR;
    //! Minute digits colour, 0xRRGGBB.
    private var _minColor   as Number  = SettingsRules.DEFAULT_MIN_COLOR;
    //! Text and icon colour, chosen white or black for contrast with _bgColor.
    private var _fgColor    as Number  = Graphics.COLOR_WHITE;
    //! Secondary colour (panel borders, empty part of the battery arc).
    private var _dimColor   as Number  = Graphics.COLOR_LT_GRAY;
    //! Left bottom-row field, one of the FIELD_* constants.
    private var _leftField  as Number  = SettingsRules.DEFAULT_LEFT_FIELD;
    //! Right bottom-row field, one of the FIELD_* constants.
    private var _rightField as Number  = SettingsRules.DEFAULT_RIGHT_FIELD;
    //! True for 24-hour time, false for 12-hour (no AM/PM shown).
    private var _use24h     as Boolean = SettingsRules.DEFAULT_USE_24H;
    //! Battery arc label mode, one of the ARCLABEL_* constants.
    private var _arcLabel   as Number  = SettingsRules.DEFAULT_ARC_LABEL;
    //! True to draw the heart-rate panel over the hour digits.
    private var _showHr     as Boolean = SettingsRules.DEFAULT_SHOW_HR;
    //! True to draw the notification panel over the minute digits.
    private var _showNotifs as Boolean = SettingsRules.DEFAULT_SHOW_NOTIFS;

    // MARK: - Lifecycle

    //! Creates the view. Called once by WatchFaceApp.getInitialView().
    function initialize() {
        WatchFace.initialize();
    }

    //! Called by the system before the first draw. Records the screen size,
    //! scales the layout to it and loads the time font.
    //! @param dc Drawing context for the screen
    function onLayout(dc as Dc) as Void {
        _screenWidth = dc.getWidth();
        _centerX     = _screenWidth / 2;
        _centerY     = dc.getHeight() / 2;
        _dateY       = FaceFormat.scaled(DATE_Y, _screenWidth);
        _timeY       = FaceFormat.scaled(TIME_Y, _screenWidth);
        _barY        = FaceFormat.scaled(BAR_Y, _screenWidth);
        _panelInset  = FaceFormat.scaled(PANEL_INSET, _screenWidth);
        _font = WatchUi.loadResource(Rez.Fonts.TimeFont) as Graphics.FontReference;
    }

    //! Called by the system when the face comes on screen. Refreshes the
    //! cached settings in case they changed while it was hidden.
    function onShow() as Void {
        loadSettings();
    }

    //! Called by WatchFaceApp when the user changes settings in Garmin Connect.
    //! Refreshes the cached settings; WatchFaceApp then requests a redraw.
    function onSettingsChanged() as Void {
        loadSettings();
    }

    //! Draws the whole face. Called by the system once a minute, and whenever
    //! a redraw is requested. Order matters: later drawing sits on top.
    //! @param dc Drawing context for the screen
    function onUpdate(dc as Dc) as Void {
        dc.setColor(_bgColor, _bgColor);
        dc.clear();
        drawBatteryArc(dc);
        drawDate(dc);
        drawTime(dc);
        drawBottomBar(dc);
    }

    //! Called by the system when the face leaves the screen. Intentionally
    //! empty: there are no sensors or timers to stop.
    function onHide() as Void {
    }

    // MARK: - Settings

    //! Reads all user settings into the cached fields and picks the contrast
    //! colours for the chosen background.
    //! Security: every value goes through SettingsRules, so a missing or
    //! invalid setting falls back to its default instead of crashing the face.
    //! Side effects: overwrites every cached setting field.
    private function loadSettings() as Void {
        _bgColor    = SettingsRules.colorOr(Application.Properties.getValue("BgColor"),      SettingsRules.DEFAULT_BG_COLOR);
        _hourColor  = SettingsRules.colorOr(Application.Properties.getValue("HourColor"),    SettingsRules.DEFAULT_HOUR_COLOR);
        _minColor   = SettingsRules.colorOr(Application.Properties.getValue("MinColor"),     SettingsRules.DEFAULT_MIN_COLOR);
        _leftField  = SettingsRules.fieldOr(Application.Properties.getValue("LeftField"),    SettingsRules.DEFAULT_LEFT_FIELD);
        _rightField = SettingsRules.fieldOr(Application.Properties.getValue("RightField"),   SettingsRules.DEFAULT_RIGHT_FIELD);
        _use24h     = SettingsRules.boolOr(Application.Properties.getValue("Use24h"),        SettingsRules.DEFAULT_USE_24H);
        _arcLabel   = SettingsRules.arcLabelOr(Application.Properties.getValue("ArcLabel"),  SettingsRules.DEFAULT_ARC_LABEL);
        _showHr     = SettingsRules.boolOr(Application.Properties.getValue("ShowHeartRate"),     SettingsRules.DEFAULT_SHOW_HR);
        _showNotifs = SettingsRules.boolOr(Application.Properties.getValue("ShowNotifications"), SettingsRules.DEFAULT_SHOW_NOTIFS);
        var dark  = FaceFormat.isDark(_bgColor);
        _fgColor  = dark ? Graphics.COLOR_WHITE   : Graphics.COLOR_BLACK;
        _dimColor = dark ? Graphics.COLOR_LT_GRAY : Graphics.COLOR_DK_GRAY;
    }

    // MARK: - Drawing

    //! Draws the date row, e.g. "SAT 20 MAY", centred near the top.
    //! @param dc Drawing context for the screen
    private function drawDate(dc as Dc) as Void {
        var now = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var dateStr = FaceFormat.dateText(now.day_of_week as Number, now.day, now.month as Number);
        dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(_centerX, _dateY, Graphics.FONT_MEDIUM, dateStr,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    //! Draws the battery arc from 10 o'clock (150°) to 2 o'clock (30°) through
    //! the top, plus the optional label at 12 o'clock. Angle, colour and label
    //! rules are in FaceFormat.
    //! @param dc Drawing context for the screen
    private function drawBatteryArc(dc as Dc) as Void {
        var stats   = System.getSystemStats();
        // Unknown battery level (null) shows an empty arc and "--", not "0%".
        var battPct = (stats.battery != null) ? FaceFormat.clampPct(stats.battery.toNumber()) : null;
        var r       = (_screenWidth / 2) - ARC_INSET;

        dc.setPenWidth(ARC_PEN);
        dc.setColor(_dimColor, Graphics.COLOR_TRANSPARENT);
        dc.drawArc(_centerX, _centerY, r, Graphics.ARC_COUNTER_CLOCKWISE,
            FaceFormat.ARC_START, FaceFormat.ARC_END);
        if (battPct != null && battPct > 0) {
            dc.setColor(FaceFormat.batteryColor(battPct), Graphics.COLOR_TRANSPARENT);
            dc.drawArc(_centerX, _centerY, r, Graphics.ARC_COUNTER_CLOCKWISE,
                FaceFormat.batteryStartAngle(battPct), FaceFormat.ARC_END);
        }
        dc.setPenWidth(1);

        var label = FaceFormat.batteryLabel(_arcLabel, battPct, stats.batteryInDays);
        if (label.length() > 0) {
            dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_centerX, _centerY - r + ARC_LABEL_DY, Graphics.FONT_XTINY, label,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    //! Draws the large two-tone time (hours left, minutes right, joined by a
    //! two-dot colon), then the heart-rate and notification panels (each only
    //! if its setting is on) on top of the outer edges of the digits.
    //! @param dc Drawing context for the screen
    private function drawTime(dc as Dc) as Void {
        var font = _font;
        if (font == null) { return; }  // only possible before onLayout()
        var clockTime = System.getClockTime();
        var hrStr  = FaceFormat.displayHour(clockTime.hour, _use24h).format("%02d");
        var minStr = clockTime.min.format("%02d");
        var y      = _timeY;
        var justL  = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;

        // Measure both halves so the whole "HH:MM" group is centred.
        var hrW    = dc.getTextDimensions(hrStr, font)[0];
        var minW   = dc.getTextDimensions(minStr, font)[0];
        var hrX    = _centerX - (hrW + COLON_GAP + minW) / 2;
        var colonX = hrX + hrW + COLON_GAP / 2;

        dc.setColor(_hourColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(hrX, y, font, hrStr, justL);
        dc.setColor(_minColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(hrX + hrW + COLON_GAP, y, font, minStr, justL);

        // Colon dots are drawn shapes (not a font glyph) so they match the
        // hour colour; the font atlas only contains digits.
        dc.setColor(_hourColor, Graphics.COLOR_TRANSPARENT);
        dc.fillCircle(colonX, y - COLON_DY, COLON_R);
        dc.fillCircle(colonX, y + COLON_DY, COLON_R);

        var panelTop = y - PANEL_H / 2;
        if (_showHr) {
            var leftX = _panelInset;
            drawPanel(dc, leftX, y, true, FaceData.heartRateText());
            FaceIcons.drawHeart(dc, leftX, panelTop, _fgColor, _bgColor);
        }
        if (_showNotifs) {
            var rightX = _screenWidth - _panelInset;
            var notifs = System.getDeviceSettings().notificationCount as Number?;
            drawPanel(dc, rightX, y, false, (notifs != null) ? notifs.toString() : "--");
            FaceIcons.drawBell(dc, rightX, panelTop, _fgColor, _bgColor);
        }
    }

    //! Draws the bottom data row: the two chosen fields joined by " • ".
    //! @param dc Drawing context for the screen
    private function drawBottomBar(dc as Dc) as Void {
        var actInfo = ActivityMonitor.getInfo();
        var l = (_leftField  != FIELD_NONE) ? FaceData.fieldValue(_leftField,  actInfo) : "";
        var r = (_rightField != FIELD_NONE) ? FaceData.fieldValue(_rightField, actInfo) : "";
        var text = FaceFormat.joinFields(l, r);
        if (text.length() > 0) {
            dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
            dc.drawText(_centerX, _barY, Graphics.FONT_SMALL, text,
                Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
        }
    }

    // MARK: - Side panels

    //! Draws a 3-sided rounded box with a value inside. The box is filled
    //! with the background colour first so it hides the digits underneath.
    //! The caller draws the icon on the top edge afterwards.
    //! @param dc Drawing context for the screen
    //! @param cx Horizontal centre of the panel in pixels
    //! @param cy Vertical centre of the panel in pixels
    //! @param openLeft True to leave the left side open (heart-rate panel,
    //!   at the screen's left edge); false to leave the right side open
    //! @param value Text shown in the box below the icon
    private function drawPanel(dc as Dc, cx as Number, cy as Number, openLeft as Boolean, value as String) as Void {
        var x  = cx - PANEL_W / 2;
        var y  = cy - PANEL_H / 2;
        var rc = PANEL_RC;
        var w  = PANEL_W;
        var h  = PANEL_H;

        dc.setColor(_bgColor, Graphics.COLOR_TRANSPARENT);
        dc.fillRectangle(x, y, w, h);

        dc.setPenWidth(1);
        dc.setColor(_dimColor, Graphics.COLOR_TRANSPARENT);
        if (openLeft) {
            dc.drawLine(x,          y,              x + w - rc, y);
            dc.drawArc( x + w - rc, y + rc,         rc, Graphics.ARC_COUNTER_CLOCKWISE, 0, 90);
            dc.drawLine(x + w,      y + rc,         x + w,      y + h - rc);
            dc.drawArc( x + w - rc, y + h - rc,     rc, Graphics.ARC_COUNTER_CLOCKWISE, 270, 360);
            dc.drawLine(x,          y + h,          x + w - rc, y + h);
        } else {
            dc.drawLine(x + rc, y,          x + w, y);
            dc.drawArc( x + rc, y + rc,     rc, Graphics.ARC_COUNTER_CLOCKWISE, 90, 180);
            dc.drawLine(x,      y + rc,     x,     y + h - rc);
            dc.drawArc( x + rc, y + h - rc, rc, Graphics.ARC_COUNTER_CLOCKWISE, 180, 270);
            dc.drawLine(x + rc, y + h,      x + w, y + h);
        }

        dc.setColor(_fgColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(cx, (y + ICON_DEPTH + y + h) / 2, Graphics.FONT_SMALL, value,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

}
