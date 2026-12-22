//
//  Domain.swift
//
//  Created by Zakk Hoyt on 6/14/23.
//
//

// This was added while preparing to support app group defaults,
// but it depends on a `URLService` type that this package doesn't have.
// Putting behind this macro for now.
#if USER_DEFAULTS_APP_GROUPS_ENABLED

extension Domain {
    var plistURL: URL {
        switch self {
        case .standard:
            URLService.standardUserDefaultsUrl
        case .appGroup:
            URLService.appGroupUserDefaultsUrl
        case .suite(let suiteName):
            URLService.suiteUserDefaultsUrl(suiteName: suiteName)
        }
    }
}

#endif
