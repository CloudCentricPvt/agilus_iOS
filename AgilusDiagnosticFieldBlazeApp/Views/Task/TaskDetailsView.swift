//
//  TaskDetailsView.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class TaskDetailsView: UIViewController {
    @IBOutlet var dateLbl: UILabel?
    @IBOutlet var titleLbl: UILabel?
    @IBOutlet var statusLbl: UILabel?
    @IBOutlet var priorityLbl: UILabel?
    @IBOutlet var descriptionLbl: UILabel?
    var taskPlanDict: Tasks?
    var dateFormatter = CustomDateFormatter()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
        
    }
    
    func setUpUI() {
        dateLbl?.text = dateFormatter.formatDateForTasks(taskPlanDict?.createdDate ?? EMPTY)
        titleLbl?.text = taskPlanDict?.subject
        statusLbl?.text = taskPlanDict?.status
        priorityLbl?.text = taskPlanDict?.priority
        descriptionLbl?.text = taskPlanDict?.description
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
}
