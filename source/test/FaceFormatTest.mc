// FaceFormatTest.mc — unit tests for FaceFormat (calculations and text formatting).
// Compiled only into test builds (`monkeyc --unit-test`); the (:test)
// annotation keeps these functions out of the shipped watch face.
// Run with: monkeydo <test.prg> fenix6 -t

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Test;

// MARK: - Layout

//! Positions are unchanged on the 260 px design screen and scale (rounded)
//! on the 240 px and 280 px screens.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function scaledMatchesDesignAndScales(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.scaled(43, 260), 43);
    Test.assertEqual(FaceFormat.scaled(135, 260), 135);
    Test.assertEqual(FaceFormat.scaled(228, 260), 228);
    Test.assertEqual(FaceFormat.scaled(228, 240), 210);   // 210.46 → 210
    Test.assertEqual(FaceFormat.scaled(135, 280), 145);   // 145.38 → 145
    Test.assertEqual(FaceFormat.scaled(30, 240), 28);     // 27.69 → 28
    return true;
}

// MARK: - Time and date

//! 12-hour mode maps 0 and 12 to 12 and wraps afternoon hours; 24-hour passes through.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function displayHourHandles12And24(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.displayHour(0, false), 12);
    Test.assertEqual(FaceFormat.displayHour(12, false), 12);
    Test.assertEqual(FaceFormat.displayHour(13, false), 1);
    Test.assertEqual(FaceFormat.displayHour(23, false), 11);
    Test.assertEqual(FaceFormat.displayHour(0, true), 0);
    Test.assertEqual(FaceFormat.displayHour(23, true), 23);
    return true;
}

//! Dates format as "DDD D MMM"; out-of-range parts show "---" instead of crashing.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function dateTextFormatsAndGuards(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.dateText(7, 20, 5), "SAT 20 MAY");
    Test.assertEqual(FaceFormat.dateText(1, 1, 1), "SUN 1 JAN");
    Test.assertEqual(FaceFormat.dateText(4, 31, 12), "WED 31 DEC");
    Test.assertEqual(FaceFormat.dateText(0, 5, 13), "--- 5 ---");
    return true;
}

// MARK: - Bottom-row fields

//! Steps abbreviate from 1000; distance converts cm to km; counts and
//! elevation show whole numbers with units.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function fieldTextsFormatValues(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.stepsText(0), "0 stp");
    Test.assertEqual(FaceFormat.stepsText(999), "999 stp");
    Test.assertEqual(FaceFormat.stepsText(1000), "1.0k stp");
    Test.assertEqual(FaceFormat.stepsText(8240), "8.2k stp");
    Test.assertEqual(FaceFormat.distanceText(530000), "5.3 km");
    Test.assertEqual(FaceFormat.distanceText(0), "0.0 km");
    Test.assertEqual(FaceFormat.elevationText(412.7), "412 m");
    Test.assertEqual(FaceFormat.elevationText(-3), "-3 m");
    Test.assertEqual(FaceFormat.countText(12, "fl"), "12 fl");
    return true;
}

//! Two values join with " • "; one value shows alone; none gives "".
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function joinFieldsHandlesEmptySides(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.joinFields("8.2k stp", "12 fl"), "8.2k stp • 12 fl");
    Test.assertEqual(FaceFormat.joinFields("8.2k stp", ""), "8.2k stp");
    Test.assertEqual(FaceFormat.joinFields("", "12 fl"), "12 fl");
    Test.assertEqual(FaceFormat.joinFields("", ""), "");
    return true;
}

// MARK: - Colour

//! Every background in the settings palette gets the expected text contrast.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function isDarkMatchesPalette(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.isDark(0x000000), true);    // Black
    Test.assertEqual(FaceFormat.isDark(0x0000FF), true);    // Blue
    Test.assertEqual(FaceFormat.isDark(0x8800CC), true);    // Purple
    Test.assertEqual(FaceFormat.isDark(0xFF0000), true);    // Red
    Test.assertEqual(FaceFormat.isDark(0x00AA00), true);    // Green (99790 < 128000)
    Test.assertEqual(FaceFormat.isDark(0xFFFFFF), false);   // White
    Test.assertEqual(FaceFormat.isDark(0xFF8000), false);   // Orange
    Test.assertEqual(FaceFormat.isDark(0xFF69B4), false);   // Pink
    Test.assertEqual(FaceFormat.isDark(0x888888), false);   // Grey
    return true;
}

// MARK: - Battery

//! Colour thresholds: green above 50, orange 25–50, red below 25.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function batteryColorThresholds(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.batteryColor(100), Graphics.COLOR_GREEN);
    Test.assertEqual(FaceFormat.batteryColor(51), Graphics.COLOR_GREEN);
    Test.assertEqual(FaceFormat.batteryColor(50), Graphics.COLOR_ORANGE);
    Test.assertEqual(FaceFormat.batteryColor(25), Graphics.COLOR_ORANGE);
    Test.assertEqual(FaceFormat.batteryColor(24), Graphics.COLOR_RED);
    return true;
}

//! The fill starts at 30° when full, 150° when empty, and out-of-range
//! readings are clamped rather than drawing past the arc.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function batteryStartAngleRangeAndClamp(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.batteryStartAngle(100), 30);
    Test.assertEqual(FaceFormat.batteryStartAngle(50), 90);
    Test.assertEqual(FaceFormat.batteryStartAngle(0), 150);
    Test.assertEqual(FaceFormat.batteryStartAngle(130), 30);
    Test.assertEqual(FaceFormat.batteryStartAngle(-5), 150);
    return true;
}

//! Label shows %, reported days, the 14-day estimate, "--" when the battery
//! level is unknown, or nothing.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function batteryLabelModes(logger as Logger) as Boolean {
    Test.assertEqual(FaceFormat.batteryLabel(ARCLABEL_PCT, 72, null), "72%");
    Test.assertEqual(FaceFormat.batteryLabel(ARCLABEL_DAYS, 72, 9.6), "9d");
    Test.assertEqual(FaceFormat.batteryLabel(ARCLABEL_DAYS, 50, null), "7d");
    Test.assertEqual(FaceFormat.batteryLabel(ARCLABEL_NONE, 72, 9.6), "");
    Test.assertEqual(FaceFormat.batteryLabel(ARCLABEL_PCT, null, null), "--");
    Test.assertEqual(FaceFormat.batteryLabel(ARCLABEL_DAYS, null, 9.6), "--");
    Test.assertEqual(FaceFormat.batteryLabel(ARCLABEL_NONE, null, null), "");
    return true;
}
