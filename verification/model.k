import std;
import config_properties from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    // 32 cases: vary duplicate flag, bad escape, empty key, limit (1 vs 4), comment flag
    for mask in 32 {
        let dup = (mask & 1) != 0;
        let bad_esc = (mask & 2) != 0;
        let empty_k = (mask & 4) != 0;
        let tight = (mask & 8) != 0;
        let has_cmt = (mask & 16) != 0;

        var doc = str("");
        if has_cmt {
            doc.append("# hdr\n");
        }
        if empty_k {
            doc.append("=orphan\n");
        } else {
            doc.append("k1=v1\n");
        }
        if dup {
            doc.append("k1=v2\n");
        } else if bad_esc {
            doc.append("k2=\\z\n");
        } else {
            doc.append("k2=a\\tb\n");
        }

        let limit = if tight { 1 } else { 4 };
        let expected = !empty_k && !dup && !bad_esc && !tight;
        var props = config_properties::Properties { .. };
        let rc = config_properties::parse_properties(props, doc[..], limit);
        let actual = rc == 0;
        let post = if expected {
            props.count == 2 && config_properties::get_value(props, "k2") == "a\tb"
        } else {
            props.count == 0 && props.error_code == rc && rc != 0
        };
        law(idx, expected, actual, post);
        idx += 1;
    }
    var p = config_properties::Properties { .. };
    let s1 = config_properties::set_property(p, "a", "x\ny");
    var fmt: u8[>..] = "";
    let f1 = config_properties::format_properties(p, fmt);
    law(idx, true, s1 == 0 && f1 == 0, config_properties::has_key(p, "a") && config_properties::get_or_default(p, "b", "d") == "d" && fmt[..] == "a=x\\ny\n");
}
