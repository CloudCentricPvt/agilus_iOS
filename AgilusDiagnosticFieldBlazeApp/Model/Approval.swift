//
//  Approval.swift
//  FieldBlaze
//
//  Created by Sakshi on 27/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import Foundation

struct Approval {
    let actorId: String?
    let createdById: String?
    let createdBy: CreatedBy?
    let createdDate: String?
    let id: String?
    let originalActorId: String?
    let processInstanceId: String?
    let processInstance: ProcessInstance?

    init(dict: [String: Any]) {
        self.actorId = dict["ActorId"] as? String
        self.createdById = dict["CreatedById"] as? String
        self.createdDate = dict["CreatedDate"] as? String
        self.id = dict["Id"] as? String
        self.originalActorId = dict["OriginalActorId"] as? String
        self.processInstanceId = dict["ProcessInstanceId"] as? String

        if let createdByDict = dict["CreatedBy"] as? [String: Any] {
            self.createdBy = CreatedBy(dict: createdByDict)
        } else {
            self.createdBy = nil
        }

        if let piDict = dict["ProcessInstance"] as? [String: Any] {
            self.processInstance = ProcessInstance(dict: piDict)
        } else {
            self.processInstance = nil
        }
    }
}

struct CreatedBy {
    let name: String?

    init(dict: [String: Any]) {
        self.name = dict["Name"] as? String
    }
}

struct ProcessInstance {
    let status: String?
    let processDefinition: ProcessDefinition?
    let submittedById: String?
    let targetObjectId: String?
    let targetObject: TargetObject?

    init(dict: [String: Any]) {
        self.status = dict["Status"] as? String
        self.submittedById = dict["SubmittedById"] as? String
        self.targetObjectId = dict["TargetObjectId"] as? String

        if let def = dict["ProcessDefinition"] as? [String: Any] {
            self.processDefinition = ProcessDefinition(dict: def)
        } else {
            self.processDefinition = nil
        }

        if let obj = dict["TargetObject"] as? [String: Any] {
            self.targetObject = TargetObject(dict: obj)
        } else {
            self.targetObject = nil
        }
    }
}

struct ProcessDefinition {
    let name: String?

    init(dict: [String: Any]) {
        self.name = dict["Name"] as? String
    }
}

struct TargetObject {
    let type: String?
    let name: String?

    init(dict: [String: Any]) {
        self.type = dict["Type"] as? String
        self.name = dict["Name"] as? String
    }
}
