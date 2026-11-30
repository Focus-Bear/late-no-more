import Foundation

var failures = 0
func check(_ condition: Bool, _ name: String) {
    print("\(condition ? "PASS" : "FAIL") \(name)")
    if !condition { failures += 1 }
}

/// The app's logger; the section under test only logs a failed open.
func addLog(text: String) {}

/// Reads the link the way Focus Bear's `AppDelegate.filterUrl` and its event-about-to-start handler do: the
/// whole link decoded once, split on `&` and `=`, then the title decoded again.
func focusBearFields(_ url: URL) -> [String: String] {
    let link = url.absoluteString
    let decoded = (link.removingPercentEncoding ?? link)
        .replacingOccurrences(of: FocusBearMeetingStart.eventAboutToStartBase + "?", with: "")
    var fields: [String: String] = [:]
    for pair in decoded.components(separatedBy: "&") {
        let parts = pair.components(separatedBy: "=")
        guard parts.count > 1 else { continue }
        fields[parts[0]] = parts[1]
    }
    fields[FocusBearMeetingStart.titleKey] = fields[FocusBearMeetingStart.titleKey]?.removingPercentEncoding
    return fields
}

/// 30 Nov 2026, 13:35 in Melbourne: the Lunch whose reminder froze the LinkedIn habit.
let lunchStart = ISO8601DateFormatter().date(from: "2026-11-30T02:35:00Z")!
let lunchEnd = ISO8601DateFormatter().date(from: "2026-11-30T02:50:00Z")!

let lunch = FocusBearMeetingStart.url(title: "Lunch", start: lunchStart, end: lunchEnd)
check(lunch != nil, "builds a link for Lunch")
let lunchFields = lunch.map(focusBearFields) ?? [:]
check(lunch?.absoluteString.hasPrefix("focusbear://event-about-to-start?") == true, "uses Focus Bear's event-about-to-start route")
check(lunchFields["announced_by"] == "late-no-more-start", "says the user is starting the meeting (announced_by=late-no-more-start)")
check(lunchFields["event_title"] == "Lunch", "carries the title")
check(lunchFields["event_start_time"].flatMap(ISO8601DateFormatter().date(from:)) == lunchStart, "carries the start")
check(lunchFields["event_end_time"].flatMap(ISO8601DateFormatter().date(from:)) == lunchEnd, "carries the end")

let awkwardTitle = "Q&A = planning / 1:1 (café)"
let awkward = FocusBearMeetingStart.url(title: awkwardTitle, start: lunchStart, end: lunchEnd)
let awkwardFields = awkward.map(focusBearFields) ?? [:]
check(awkwardFields["event_title"] == awkwardTitle, "a title with & and = arrives whole")
check(awkwardFields["announced_by"] == "late-no-more-start", "an awkward title does not swallow announced_by")
check(awkwardFields["event_end_time"].flatMap(ISO8601DateFormatter().date(from:)) == lunchEnd, "an awkward title does not swallow the end")

if failures > 0 {
    print("\(failures) failure(s)")
    exit(1)
}
print("All FocusBearMeetingStart tests passed")
