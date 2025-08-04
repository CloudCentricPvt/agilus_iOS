//
//  TaskViewVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 30/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit

class TaskViewVC: UIViewController {
    @IBOutlet var vw: UIView?
    @IBOutlet var titleLabl: UILabel?
    @IBOutlet var priorityLabl: UILabel?
    @IBOutlet var statusLbl: UILabel?
    @IBOutlet var dueDateLbl: UILabel?
    @IBOutlet var assignToLbl: UILabel?
    @IBOutlet var createdDateLbl: UILabel?
    @IBOutlet var descriptionLbl: UILabel?
    @IBOutlet var floatingButton: UIButton?
    var task: Tasks?

    override func viewDidLoad() {
        super.viewDidLoad()
        floatingButton?.layer.cornerRadius = 25
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
        DispatchQueue.main.async {
            self.setUPUI()
        }
    }
    
    func setUPUI() {
        titleLabl?.text = task?.subject
        priorityLabl?.text = task?.priority
        statusLbl?.text = task?.status
        dueDateLbl?.text = task?.activityDate
        descriptionLbl?.text = task?.description
        assignToLbl?.text = task?.owner?.name
        createdDateLbl?.text = task?.createdDate
    }
    
    @IBAction func addIconaAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Task", bundle: storyboardBundle)
        let createNewTask = storyboard.instantiateViewController(withIdentifier: "CreateNewTask") as! CreateNewTask
        createNewTask.isForUpdate = true
        createNewTask.task = task ?? Tasks(dict: [:])
        self.navigationController?.pushViewController(createNewTask, animated: true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
}
