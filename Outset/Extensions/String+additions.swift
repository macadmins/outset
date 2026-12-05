//
//  String+additions.swift
//  Outset
//
//  Created by Bart E Reardon on 5/9/2023.
//

import Foundation

extension String {
    func camelCaseToUnderscored() -> String {
        let regex = try? NSRegularExpression(pattern: "([a-z])([A-Z])", options: [])
        let range = NSRange(location: 0, length: utf16.count)
        return regex?.stringByReplacingMatches(in: self, options: [], range: range, withTemplate: "$1_$2").lowercased() ?? self
    }

    /// The string as a single `/bin/sh` word, for paths used as the command itself.
    /// Wraps in single quotes and rewrites each embedded `'` as `'\''`
    /// (close quote, escaped quote, reopen), so spaces, quotes and `$` are literal.
    var shellQuoted: String {
        // replacingOccurrences rather than replacing(_:with:), which needs macOS 13
        "'" + replacingOccurrences(of: "'", with: "'\\''") + "'"
    }
}

func getValueForKey(_ key: String, inArray array: [String: String]) -> String? {
    // short function that treats a [String: String] as a key value pair.
    return array[key]
}
