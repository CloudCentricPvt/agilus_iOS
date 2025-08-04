//
//  TaskVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import Speech

class TaskVC: UIViewController {
    @IBOutlet var tablview: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var backBtn: UIButton?
    var dateFormatter = CustomDateFormatter()
    var tasks: [Tasks]?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestureToDismissKeyboard()
        floatingButton?.layer.cornerRadius = 25
        tablview?.rowHeight = UITableView.automaticDimension
        tablview?.estimatedRowHeight = 75
        Utility.getAlltasks { success in
            if success {
                self.tasks = GlobalData.allTasks
                if self.tasks?.count ?? 0 > 0 {
                    DispatchQueue.main.async {
                        self.tablview?.reloadData()
                        self.noDataFoundVw?.isHidden = true
                    }
                } else {
                    DispatchQueue.main.async {
                        self.noDataFoundVw?.isHidden = false
                        self.tablview?.isHidden = true
                    }
                }
            }
        }
    }
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func addIconaAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Task", bundle: storyboardBundle)
        let createNewTask = storyboard.instantiateViewController(withIdentifier: "CreateNewTask") as! CreateNewTask
        self.navigationController?.pushViewController(createNewTask, animated: true)
    }
}

extension TaskVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tasks?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell", for: indexPath) as? TaskCell else {
            return UITableViewCell()
        }
        let tasksDict = tasks?[indexPath.row]
        cell.titleLabl?.text = (tasksDict?.status?.isEmpty ?? false) ? "N/A" : tasksDict?.status
        cell.statusLbl?.text = (tasksDict?.status?.isEmpty ?? false) ? "N/A" : tasksDict?.status
        
        cell.dateLbl?.text = dateFormatter.formatDateForTasks(tasksDict?.createdDate ?? EMPTY)
        let priority = tasksDict?.priority
        if priority == "High" {
            cell.priorityLabl?.text = "High"
            cell.priorityLabl?.textColor = .red
        } else if priority == "Normal" {
            cell.priorityLabl?.text = "Normal"
            cell.priorityLabl?.textColor = .green
        } else {
            cell.priorityLabl?.textColor = .gray
        }
        cell.dueDateLbl?.text = (tasksDict?.activityDate?.isEmpty ?? false) ? "N/A" : tasksDict?.activityDate
        cell.dateLbl?.text = (tasksDict?.createdDate?.isEmpty ?? false) ? "N/A" : tasksDict?.createdDate
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let tasksDict = tasks?[indexPath.row]
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Task", bundle: storyboardBundle)
        let taskDetailsView = storyboard.instantiateViewController(withIdentifier: "TaskViewVC") as! TaskViewVC
        taskDetailsView.task = tasksDict
        self.navigationController?.pushViewController(taskDetailsView, animated: true)
    }
}

class TaskCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var titleLabl: UILabel?
    @IBOutlet var priorityLabl: UILabel?
    @IBOutlet var statusLbl: UILabel?
    @IBOutlet var dueDateLbl: UILabel?
    @IBOutlet var assignToLbl: UILabel?
    @IBOutlet var dateLbl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
