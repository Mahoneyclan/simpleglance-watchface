// SettingsRulesTest.mc — unit tests for SettingsRules (settings validation).
// Compiled only into test builds (`monkeyc --unit-test`); the (:test)
// annotation keeps these functions out of the shipped watch face.
// Run with: monkeydo <test.prg> fenix6 -t

import Toybox.Lang;
import Toybox.Test;

// MARK: - Colours

//! A valid colour is kept unchanged.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function colorOrKeepsValidColor(logger as Logger) as Boolean {
    Test.assertEqual(SettingsRules.colorOr(0xFF8000, 0x000000), 0xFF8000);
    Test.assertEqual(SettingsRules.colorOr(0x000000, 0xFFFFFF), 0x000000);
    Test.assertEqual(SettingsRules.colorOr(0xFFFFFF, 0x000000), 0xFFFFFF);
    return true;
}

//! Missing, wrong-type and out-of-range colours fall back to the default.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function colorOrRejectsInvalidColor(logger as Logger) as Boolean {
    Test.assertEqual(SettingsRules.colorOr(null, 0x123456), 0x123456);
    Test.assertEqual(SettingsRules.colorOr("0xFF0000", 0x123456), 0x123456);
    Test.assertEqual(SettingsRules.colorOr(-1, 0x123456), 0x123456);
    Test.assertEqual(SettingsRules.colorOr(0x1000000, 0x123456), 0x123456);
    return true;
}

// MARK: - Bottom-row fields

//! Every field the face can show is kept.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function fieldOrKeepsKnownFields(logger as Logger) as Boolean {
    var known = [FIELD_NONE, FIELD_STEPS, FIELD_CALORIES, FIELD_DISTANCE,
                 FIELD_FLOORS, FIELD_ACTIVE_MIN, FIELD_ELEVATION];
    for (var i = 0; i < known.size(); i++) {
        Test.assertEqual(SettingsRules.fieldOr(known[i], FIELD_STEPS), known[i]);
    }
    return true;
}

//! The retired HeartRate value (6), unknown numbers and non-numbers fall back.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function fieldOrRejectsUnknownFields(logger as Logger) as Boolean {
    Test.assertEqual(SettingsRules.fieldOr(6, FIELD_STEPS), FIELD_STEPS);
    Test.assertEqual(SettingsRules.fieldOr(8, FIELD_STEPS), FIELD_STEPS);
    Test.assertEqual(SettingsRules.fieldOr(-1, FIELD_FLOORS), FIELD_FLOORS);
    Test.assertEqual(SettingsRules.fieldOr(null, FIELD_FLOORS), FIELD_FLOORS);
    Test.assertEqual(SettingsRules.fieldOr(true, FIELD_FLOORS), FIELD_FLOORS);
    return true;
}

// MARK: - Arc label and 24-hour

//! Known arc label modes are kept; anything else falls back.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function arcLabelOrValidatesRange(logger as Logger) as Boolean {
    Test.assertEqual(SettingsRules.arcLabelOr(ARCLABEL_NONE, ARCLABEL_PCT), ARCLABEL_NONE);
    Test.assertEqual(SettingsRules.arcLabelOr(ARCLABEL_DAYS, ARCLABEL_PCT), ARCLABEL_DAYS);
    Test.assertEqual(SettingsRules.arcLabelOr(3, ARCLABEL_PCT), ARCLABEL_PCT);
    Test.assertEqual(SettingsRules.arcLabelOr(-1, ARCLABEL_PCT), ARCLABEL_PCT);
    Test.assertEqual(SettingsRules.arcLabelOr(null, ARCLABEL_PCT), ARCLABEL_PCT);
    return true;
}

//! Booleans are kept; null and non-Booleans fall back.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function boolOrRequiresBoolean(logger as Logger) as Boolean {
    Test.assertEqual(SettingsRules.boolOr(true, false), true);
    Test.assertEqual(SettingsRules.boolOr(false, true), false);
    Test.assertEqual(SettingsRules.boolOr(null, true), true);
    Test.assertEqual(SettingsRules.boolOr(1, false), false);
    return true;
}

// MARK: - Defaults

//! Pins the fallback defaults to the values in resources/settings/properties.xml,
//! so a bad value behaves like a fresh install. This test cannot read the XML:
//! if a default changes there, update SettingsRules and this test together.
//! @param logger Test logger supplied by the runner (unused)
//! @return true when every assertion passes; a failed assertion throws
(:test)
function defaultsArePinnedToPropertiesXml(logger as Logger) as Boolean {
    Test.assertEqual(SettingsRules.DEFAULT_BG_COLOR, 0x000000);
    Test.assertEqual(SettingsRules.DEFAULT_HOUR_COLOR, 0xFFFFFF);
    Test.assertEqual(SettingsRules.DEFAULT_MIN_COLOR, 0xFF8000);
    Test.assertEqual(SettingsRules.DEFAULT_LEFT_FIELD, 1);
    Test.assertEqual(SettingsRules.DEFAULT_RIGHT_FIELD, 4);
    Test.assertEqual(SettingsRules.DEFAULT_USE_24H, false);
    Test.assertEqual(SettingsRules.DEFAULT_ARC_LABEL, 1);
    Test.assertEqual(SettingsRules.DEFAULT_SHOW_HR, true);
    Test.assertEqual(SettingsRules.DEFAULT_SHOW_NOTIFS, true);
    return true;
}
