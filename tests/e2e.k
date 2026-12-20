import std;
import config_properties from "..";

fn main() {
    var props = config_properties::Properties { .. };
    let rc0 = config_properties::parse_properties(props, "# comment\nhost = localhost\nport: 8080\nmsg = hi\\nthere\n", 16);
    assert(rc0 == 0 && props.count == 3);
    assert(config_properties::get_value(props, "host") == "localhost");
    assert(config_properties::get_value(props, "port") == "8080");
    assert(config_properties::get_value(props, "msg") == "hi\nthere");

    // Duplicate key rejected without clobbering existing parsed state
    let rc_dup = config_properties::parse_properties(props, "a=1\na=2\n", 16);
    assert(rc_dup == 2 && props.error_line == 2);
    assert(config_properties::properties_diagnostic(rc_dup) == "duplicate_key");
    assert(props.count == 3 && config_properties::get_value(props, "host") == "localhost");

    // Invalid escape rejected
    var p2 = config_properties::Properties { .. };
    let rc_esc = config_properties::parse_properties(p2, "bad = \\q", 16);
    assert(rc_esc == 3 && config_properties::properties_diagnostic(rc_esc) == "invalid_escape");

    // Isolated replay
    var p3 = config_properties::Properties { .. };
    assert(config_properties::parse_properties(p3, "! banner\nalpha=1\nbeta=2", 4) == 0 && p3.count == 2);
    print("E2E OK");
}
