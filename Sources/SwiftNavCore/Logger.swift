//
//  Logger.swift
//  SwiftNavCore 
//
//  Created by Jaiprakash Sharma on 20/06/25.
//

public protocol Logger {
    func log(_ value: String)
}

public class EmptyLog: Logger {
    public init() {}
    public func log(_ value: String) {}
}

public class DebugLog: Logger {
    public init() {}
    public func log(_ value: String) {
        print(value)
    }
}

