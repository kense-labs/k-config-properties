import std;
import config_properties from "..";

fn main() {
    var props = config_properties::Properties { .. };
    let rc0 = config_properties::parse_properties(props, "# comment\nhost = localhost\nport: 8080\nmsg = hi\\nthere\n", 16);
    assert(rc0 == 0 && props.count == 3);
    assert(config_properties::get_value(props, "host") == "localhost");
    assert(config_properties::get_value(props, "port") == "8080");
    assert(config_properties::get_value(props, "msg") == "hi\nthere");
    assert(config_properties::has_key(props, "host") && !config_properties::has_key(props, "missing"));
    assert(config_properties::get_or_default(props, "missing", "def") == "def");
    assert(config_properties::get_or_default(props, "port", "0") == "8080");

    // Duplicate key rejected without clobbering existing parsed state
    let rc_dup = config_properties::parse_properties(props, "a=1\na=2\n", 16);
    assert(rc_dup == 2 && props.error_line == 2);
    assert(config_properties::properties_diagnostic(rc_dup) == "duplicate_key");
    assert(props.count == 3 && config_properties::get_value(props, "host") == "localhost");

    // set_property & format_properties round-trip
    assert(config_properties::set_property(props, "port", "9090") == 0 && config_properties::get_value(props, "port") == "9090");
    assert(config_properties::set_property(props, "env", "prod") == 0 && props.count == 4);
    assert(config_properties::set_property(props, "", "x") == 1);
    var formatted: u8[>..] = "";
    assert(config_properties::format_properties(props, formatted) == 0);
    var reparsed = config_properties::Properties { .. };
    assert(config_properties::parse_properties(reparsed, formatted[..], 16) == 0 && reparsed.count == 4 && config_properties::get_value(reparsed, "msg") == "hi\nthere");

    // Invalid escape rejected
    var p2 = config_properties::Properties { .. };
    let rc_esc = config_properties::parse_properties(p2, "bad = \\q", 16);
    assert(rc_esc == 3 && config_properties::properties_diagnostic(rc_esc) == "invalid_escape");

    // Isolated replay
    var p3 = config_properties::Properties { .. };
    assert(config_properties::parse_properties(p3, "! banner\nalpha=1\nbeta=2", 4) == 0 && p3.count == 2);

    // Edge cases: default limit, whitespace trimming, escapes, empty key, trailing backslash, capacity, diagnostics
    assert(config_properties::get_value(p3, "missing") == "");
    var p4 = config_properties::Properties { .. };
    assert(config_properties::parse_properties(p4, "  k1 = a\\\\b\\t\\r  \n", 0) == 0 && p4.count == 1);
    assert(config_properties::parse_properties(p4, "=noname\n", 8) == 1);
    assert(config_properties::parse_properties(p4, "k=trail\\", 8) == 3);
    assert(config_properties::parse_properties(p4, "a=1\nb=2\n", 1) == 4);
    assert(config_properties::properties_diagnostic(0) == "ok");
    assert(config_properties::properties_diagnostic(1) == "empty_key");
    assert(config_properties::properties_diagnostic(4) == "capacity_exceeded");
    assert(config_properties::properties_diagnostic(99) == "unknown_error");
    print("E2E OK");
}
