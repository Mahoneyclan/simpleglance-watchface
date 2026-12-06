// FaceFormat.mc — pure calculations and text formatting for the watch face.
// Used by WatchFaceView. Holds every rule that turns a raw reading into what
// is drawn (hour, date, field text, battery arc angle/colour/label, contrast,
// layout scaling), with no device calls, so each rule can be unit tested
// (see source/test/FaceFormatTest.mc).

import Toybox.Graphics;
import Toybox.Lang;

//! Pure functions that turn watch readings into on-screen values.
//! All functions are side-effect free and safe to call from any context.
module FaceFormat {

    // MARK: - Layout

    //! Screen width, in pixels, that the layout positions were designed on
    //! (fenix 6 / 6 Pro). Other screens scale positions from this.
    const DESIGN_WIDTH = 260;

    //! Scales a position designed for the 260 px screen to the actual screen,
    //! rounding to the nearest pixel.
    //! Only positions are scaled: the time digits are a fixed-size bitmap font
    //! and system fonts are sized by each watch, so sizes stay as designed.
    //! @param px Position on the 260 px design
    //! @param screenWidth Actual screen width in pixels
    //! @return The equivalent position on the actual screen
    function scaled(px as Number, screenWidth as Number) as Number {
        return (px * screenWidth + DESIGN_WIDTH / 2) / DESIGN_WIDTH;
    }

    // MARK: - Time and date

    //! Converts a 0–23 clock hour to the hour shown on the face.
    //! In 12-hour mode, midnight and noon show as 12 (no AM/PM is drawn).
    //! @param hour Clock hour, 0–23
    //! @param use24h True for 24-hour display
    //! @return The hour to display (0–23, or 1–12)
    function displayHour(hour as Number, use24h as Boolean) as Number {
        if (use24h) {
            return hour;
        }
        var h = hour % 12;
        return (h == 0) ? 12 : h;
    }

    //! Builds the date row text, e.g. "SAT 20 MAY".
    //! English names are hard-coded because the face only ships in English
    //! (manifest.xml lists "eng"). Out-of-range inputs show "---" rather than
    //! crashing on an array index.
    //! @param dayOfWeek Day of week as Gregorian reports it, 1 = Sunday … 7 = Saturday
    //! @param day Day of month, 1–31
    //! @param month Month, 1 = January … 12 = December
    //! @return The formatted date
    function dateText(dayOfWeek as Number, day as Number, month as Number) as String {
        var days   = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"];
        var months = ["JAN", "FEB", "MAR", "APR", "MAY", "JUN",
                      "JUL", "AUG", "SEP", "OCT", "NOV", "DEC"];
        var dayName   = (dayOfWeek >= 1 && dayOfWeek <= 7) ? days[dayOfWeek - 1] : "---";
        var monthName = (month >= 1 && month <= 12) ? months[month - 1] : "---";
        return Lang.format("$1$ $2$ $3$", [dayName, day.format("%d"), monthName]);
    }

    // MARK: - Bottom-row fields

    //! Formats a step count, abbreviating 1000 and over, e.g. "850 stp", "8.2k stp".
    //! @param steps Steps today
    //! @return The formatted value
    function stepsText(steps as Number) as String {
        return steps >= 1000
            ? Lang.format("$1$k stp", [(steps / 1000.0).format("%.1f")])
            : steps.toString() + " stp";
    }

    //! Formats a distance in kilometres with one decimal, e.g. "5.3 km".
    //! Always metric: the watch's unit setting is not read (README "Known issues").
    //! @param centimetres Distance as the watch reports it (100000 cm = 1 km)
    //! @return The formatted value
    function distanceText(centimetres as Number) as String {
        return (centimetres.toFloat() / 100000.0).format("%.1f") + " km";
    }

    //! Formats an elevation in whole metres, e.g. "412 m".
    //! @param metres Elevation from the barometric sensor history
    //! @return The formatted value
    function elevationText(metres as Numeric) as String {
        return metres.toNumber().toString() + " m";
    }

    //! Formats a whole-number reading with a short unit, e.g. "1840 cal", "12 fl".
    //! @param value The reading
    //! @param unit Unit label shown after the value
    //! @return The formatted value
    function countText(value as Number, unit as String) as String {
        return value.toString() + " " + unit;
    }

    //! Joins the two bottom-row values with " • ", or returns whichever one is
    //! non-empty, or "" if both are empty.
    //! @param left Left field text ("" when the field is None)
    //! @param right Right field text ("" when the field is None)
    //! @return The bottom-row text
    function joinFields(left as String, right as String) as String {
        if (left.length() > 0 && right.length() > 0) {
            return left + " • " + right;
        }
        return (left.length() > 0) ? left : right;
    }

    // MARK: - Colour

    //! Decides whether a background is dark enough to need white text.
    //! Uses the standard perceived-brightness weights (0.299 R, 0.587 G,
    //! 0.114 B, scaled ×1000 to stay in whole numbers). 128000 is the
    //! mid-point (128 × 1000) of the 0–255 brightness range.
    //! @param color Colour as 0xRRGGBB
    //! @return True if the colour is darker than mid-grey
    function isDark(color as Number) as Boolean {
        var r = (color >> 16) & 0xFF;
        var g = (color >>  8) & 0xFF;
        var b =  color        & 0xFF;
        return (r * 299 + g * 587 + b * 114) < 128000;
    }

    // MARK: - Battery

    //! Battery arc start angle in degrees: 2 o'clock (0° is 3 o'clock, angles
    //! increase counter-clockwise).
    const ARC_START = 30;
    //! Battery arc end angle in degrees: 10 o'clock.
    const ARC_END   = 150;

    //! Keeps a battery percentage within 0–100, since the arc maths assumes it.
    //! @param pct Battery percentage as reported
    //! @return pct clamped to 0–100
    function clampPct(pct as Number) as Number {
        return (pct < 0) ? 0 : ((pct > 100) ? 100 : pct);
    }

    //! Picks the battery arc colour: green above 50%, orange 25–50%, red below 25%.
    //! @param pct Battery percentage, 0–100
    //! @return A Graphics colour constant
    function batteryColor(pct as Number) as Number {
        return pct > 50  ? Graphics.COLOR_GREEN
             : pct >= 25 ? Graphics.COLOR_ORANGE
             :             Graphics.COLOR_RED;
    }

    //! Start angle of the coloured battery fill. The arc runs counter-clockwise
    //! from 30° (2 o'clock) to 150° (10 o'clock); the fill is anchored at 150°,
    //! so as the battery drains the start moves from 30° toward 150° and the
    //! 2 o'clock end empties first.
    //! @param pct Battery percentage (clamped to 0–100)
    //! @return Start angle in degrees, 30 (full) to 150 (empty)
    function batteryStartAngle(pct as Number) as Number {
        return ARC_START + (100 - clampPct(pct)) * (ARC_END - ARC_START) / 100;
    }

    //! Builds the optional label shown at 12 o'clock inside the battery arc.
    //! @param mode One of the ARCLABEL_* constants
    //! @param pct Battery percentage, 0–100, or null if the watch doesn't report it
    //! @param days Days remaining as the watch reports it, or null if it doesn't
    //! @return "72%", "9d", "--" when the battery level is unknown, or "" for ARCLABEL_NONE
    function batteryLabel(mode as Number, pct as Number?, days as Numeric?) as String {
        if (mode == ARCLABEL_NONE) {
            return "";
        }
        if (pct == null) {
            return "--";
        }
        if (mode == ARCLABEL_PCT) {
            return pct.toString() + "%";
        }
        if (mode == ARCLABEL_DAYS) {
            if (days != null) {
                return days.toNumber().toString() + "d";
            }
            // Rough estimate when the watch doesn't report days left:
            // assumes a full charge lasts 14 days (fenix 6 smartwatch mode).
            return (pct * 14 / 100).toString() + "d";
        }
        return "";
    }

}
