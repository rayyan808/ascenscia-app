//
//  NoteObserver.swift
//  Runner
//
//  Created by Rayyan Jafri on 18/08/2021.
//

import Foundation
class NoteObserver: NSObject {
    @objc var objectToObserve: NoteObject
    var observation: NSKeyValueObservation?
    
    init(object: NoteObject) {
        objectToObserve = object
        super.init()
        
        observation = observe(
            \.objectToObserve.makingNote,
            options: [.old, .new]
        ) { object, change in
            print("Making Note changed from: \(change.oldValue!), updated to: \(change.newValue!)")
        }
    }
}
