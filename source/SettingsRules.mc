// SettingsRules.mc — setting identifiers, defaults and validation rules.
// Used by WatchFaceView.loadSettings(). Kept separate from the view, with no
// drawing or device calls, so the rules can be unit tested
// (see source/test/SettingsRulesTest.mc).

import Toybox.Lang;

// MARK: - Setting values

// ── Field identifiers — match listEntry values in settings.xml ────────────────
// These numbers are stored in the user's settings, so they are permanent.
// 6 was HeartRate (removed from the bottom row in 1.3.x); do not reuse it.
//! Bottom-row field: show nothing.
const FIELD_NONE       = 0 as Number;
//! Bottom-row field: today's step count.
const FIELD_STEPS      = 1 as Number;
//! Bottom-row field: today's calories.
const FIELD_CALORIES   = 2 as Number;
//! Bottom-row field: today's distance (always shown in km).
const FIELD_DISTANCE   = 3 as Number;
//! Bottom-row field: floors climbed today.
const FIELD_FLOORS     = 4 as Number;
//! Bottom-row field: today's active (intensity) minutes.
const FIELD_ACTIVE_MIN = 5 as Number;
//! Bottom-row field: latest barometric elevation (always shown in metres).
const FIELD_ELEVATION  = 7 as Number;
// ── Arc label modes — match the ArcLabel setting in settings.xml ─────────────
//! Battery arc label: none.
const ARCLABEL_NONE = 0 as Number;
//! Battery arc label: battery percentage, e.g. "72%".
const ARCLABEL_PCT  = 1 as Number;
//! Battery arc label: estimated days remaining, e.g. "9d".
const ARCLABEL_DAYS = 2 as Number;

//! Defaults and validation for the settings stored by Garmin Connect.
//! Security: setting values are treated as untrusted input. Garmin Connect's
//! list pickers normally only store valid values, but a missing, corrupt or
//! out-of-date value (e.g. a retired field number) must fall back to a default
//! rather than crash the face.
module SettingsRules {

    // MARK: - Defaults
    // These must match the defaults in resources/settings/properties.xml.

    //! Default background colour (black).
    const DEFAULT_BG_COLOR    = 0x000000 as Number;
    //! Default hour digits colour (white).
    const DEFAULT_HOUR_COLOR  = 0xFFFFFF as Number;
    //! Default minute digits colour (orange).
    const DEFAULT_MIN_COLOR   = 0xFF8000 as Number;
    //! Default left bottom-row field (Steps).
    const DEFAULT_LEFT_FIELD  = FIELD_STEPS;
    //! Default right bottom-row field (Floors).
    const DEFAULT_RIGHT_FIELD = FIELD_FLOORS;
    //! Default clock mode (12-hour).
    const DEFAULT_USE_24H     = false;
    //! Default battery arc label (percentage).
    const DEFAULT_ARC_LABEL   = ARCLABEL_PCT;
    //! Default for the heart-rate panel (shown, as before the setting existed).
    const DEFAULT_SHOW_HR     = true;
    //! Default for the notification panel (shown, as before the setting existed).
    const DEFAULT_SHOW_NOTIFS = true;

    // MARK: - Rules

    //! Returns a stored colour if it is a valid 0xRRGGBB number.
    //! @param value Raw value from Application.Properties (may be null or any type)
    //! @param fallback Colour to use when value is invalid
    //! @return value if it is a Number in 0x000000–0xFFFFFF, otherwise fallback
    function colorOr(value as Object?, fallback as Number) as Number {
        if (value instanceof Number && value >= 0x000000 && value <= 0xFFFFFF) {
            return value;
        }
        return fallback;
    }

    //! Returns a stored bottom-row field if it is one the face can show.
    //! The retired value 6 (HeartRate) counts as invalid.
    //! @param value Raw value from Application.Properties (may be null or any type)
    //! @param fallback Field to use when value is invalid
    //! @return value if it is one of the FIELD_* constants, otherwise fallback
    function fieldOr(value as Object?, fallback as Number) as Number {
        if (value instanceof Number) {
            if (value == FIELD_NONE || value == FIELD_STEPS || value == FIELD_CALORIES
                    || value == FIELD_DISTANCE || value == FIELD_FLOORS
                    || value == FIELD_ACTIVE_MIN || value == FIELD_ELEVATION) {
                return value;
            }
        }
        return fallback;
    }

    //! Returns a stored arc label mode if it is a known one.
    //! @param value Raw value from Application.Properties (may be null or any type)
    //! @param fallback Mode to use when value is invalid
    //! @return value if it is one of the ARCLABEL_* constants, otherwise fallback
    function arcLabelOr(value as Object?, fallback as Number) as Number {
        if (value instanceof Number && value >= ARCLABEL_NONE && value <= ARCLABEL_DAYS) {
            return value;
        }
        return fallback;
    }

    //! Returns a stored on/off setting if it really is a Boolean.
    //! @param value Raw value from Application.Properties (may be null or any type)
    //! @param fallback Value to use when value is not a Boolean
    //! @return value if it is a Boolean, otherwise fallback
    function boolOr(value as Object?, fallback as Boolean) as Boolean {
        if (value instanceof Boolean) {
            return value;
        }
        return fallback;
    }

}
