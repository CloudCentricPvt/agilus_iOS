//
//  ApprovalVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 27/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import SalesforceSDKCore

class ApprovalVC: UIViewController, ApprovalCellDelegate {
    @IBOutlet var tableView: UITableView?
    @IBOutlet var headerBtnsView: UIView?
    @IBOutlet var allButton: UIButton?
    @IBOutlet var leavesButton: UIButton?
    @IBOutlet var expensesButton: UIButton?
    @IBOutlet var visitsButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    //popup Outlets
    @IBOutlet var commentVw: UIView?
    @IBOutlet var commentInnerVw: UIView?
    @IBOutlet var enterCommentTxtFld: UITextField?
    @IBOutlet var cancelBtn: UIButton?
    @IBOutlet var submitBtn: UIButton?
    var approvals = [Approval]()
    var customDateFormatter = CustomDateFormatter()
    var allEnable: Bool = true
    var leaveEnable: Bool = false
    var expensesEnable: Bool = false
    var visitsEnable: Bool = false
    var completionHandler: ((Scheme) -> Void)?
    var selectedApprovalIndex: Int?
    var submitClicked: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        addTapGestureToDismissKeyboard()
    }
    
    func setupUI() {
        Utility.getAllApprovals { success in
            if success {
                self.approvals = GlobalData.allapproval
                DispatchQueue.main.async {
                    if self.approvals.count > 0 {
                        self.tableView?.reloadData()
                        self.noDataFoundVw?.isHidden = true
                    } else {
                        self.noDataFoundVw?.isHidden = false
                        self.tableView?.isHidden = true
                    }
                }
            }
        }
        allButton?.layer.cornerRadius = 17.5
        leavesButton?.layer.cornerRadius = 17.5
        expensesButton?.layer.cornerRadius = 17.5
        visitsButton?.layer.cornerRadius = 17.5
        allButton?.borderWidth = 1.5
        allButton?.borderColor = UIColor(red: 62.0/255.0,
                                         green: 197.0/255.0,
                                         blue: 154.0/255.0,
                                         alpha: 1)
        allButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                             green: 197.0/255.0,
                                             blue: 154.0/255.0,
                                             alpha: 1)
        allButton?.setTitleColor(.white, for: .normal)
        leavesButton?.borderWidth = 1.5
        leavesButton?.borderColor = UIColor(red: 62.0/255.0,
                                            green: 197.0/255.0,
                                            blue: 154.0/255.0,
                                            alpha: 1)
        expensesButton?.borderWidth = 1.5
        expensesButton?.borderColor = UIColor(red: 62.0/255.0,
                                              green: 197.0/255.0,
                                              blue: 154.0/255.0,
                                              alpha: 1)
        visitsButton?.borderWidth = 1.5
        visitsButton?.borderColor = UIColor(red: 62.0/255.0,
                                            green: 197.0/255.0,
                                            blue: 154.0/255.0,
                                            alpha: 1)
        
        commentVw?.layer.cornerRadius = 10
        commentInnerVw?.layer.cornerRadius = 10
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
    
    @IBAction func optionsBtnAction( _ sender: UIButton) {
        allEnable = false
        leaveEnable = false
        expensesEnable = false
        visitsEnable = false
        allButton?.backgroundColor = .white
        allButton?.setTitleColor(UIColor(red: 62.0/255.0,
                                         green: 197.0/255.0,
                                         blue: 154.0/255.0,
                                         alpha: 1), for: .normal)
        
        leavesButton?.backgroundColor = .white
        leavesButton?.setTitleColor(UIColor(red: 62.0/255.0,
                                            green: 197.0/255.0,
                                            blue: 154.0/255.0,
                                            alpha: 1), for: .normal)
        
        expensesButton?.backgroundColor = .white
        expensesButton?.setTitleColor(UIColor(red: 62.0/255.0,
                                              green: 197.0/255.0,
                                              blue: 154.0/255.0,
                                              alpha: 1), for: .normal)
        
        visitsButton?.backgroundColor = .white
        visitsButton?.setTitleColor(UIColor(red: 62.0/255.0,
                                            green: 197.0/255.0,
                                            blue: 154.0/255.0,
                                            alpha: 1), for: .normal)
        switch sender.tag {
        case 101:
            self.approvals = GlobalData.allapproval
            allEnable = true
            allButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                                 green: 197.0/255.0,
                                                 blue: 154.0/255.0,
                                                 alpha: 1)
            allButton?.setTitleColor(.white, for: .normal)
            
        case 102:
            self.approvals = GlobalData.allapproval.filter({ $0.processInstance?.targetObject?.type == "Leave__c" })
            leaveEnable = true
            leavesButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                                    green: 197.0/255.0,
                                                    blue: 154.0/255.0,
                                                    alpha: 1)
            leavesButton?.setTitleColor(.white, for: .normal)
        case 103:
            self.approvals = GlobalData.allapproval.filter({ $0.processInstance?.targetObject?.type == "Order" })
            expensesEnable = true
            expensesButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                                      green: 197.0/255.0,
                                                      blue: 154.0/255.0,
                                                      alpha: 1)
            expensesButton?.setTitleColor(.white, for: .normal)
        case 104:
            self.approvals = GlobalData.allapproval.filter({ $0.processInstance?.targetObject?.type == "Visit__c" })
            visitsEnable = true
            visitsButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                                    green: 197.0/255.0,
                                                    blue: 154.0/255.0,
                                                    alpha: 1)
            visitsButton?.setTitleColor(.white, for: .normal)
        default:
            break
        }
        
        DispatchQueue.main.async {
            if self.approvals.count > 0 {
                self.tableView?.reloadData()
                self.noDataFoundVw?.isHidden = true
                self.tableView?.isHidden = false
            } else {
                self.noDataFoundVw?.isHidden = false
                self.tableView?.isHidden = true
            }
        }
    }
    
    func showCustomView() {
        let backgroundButton = UIButton(frame: self.view.bounds)
        backgroundButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        backgroundButton.tag = 101
        backgroundButton.addTarget(self, action: #selector(dismissCustomView), for: .touchUpInside)
        self.view.addSubview(backgroundButton)
        if commentVw?.superview == nil {
            commentVw?.center = self.view.center
            self.view.addSubview(commentVw ?? UIView())
        }
        commentVw?.isHidden = false
        commentVw?.alpha = 0.0
        UIView.animate(withDuration: 0.3) {
            self.commentVw?.alpha = 1.0
        }
    }
    
    func formattedDuration(start: String?, end: String?) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy/MM/dd"
        if let start = start,
           let end = end,
           let startDate = inputFormatter.date(from: start),
           let endDate = inputFormatter.date(from: end) {
            return "\(outputFormatter.string(from: startDate)) - \(outputFormatter.string(from: endDate))"
        }
        return ""
    }
    
    @IBAction func cancelAction() {
        dismissCustomView()
    }
    
    @objc func dismissCustomView() {
        self.view.viewWithTag(101)?.removeFromSuperview()
        commentVw?.removeFromSuperview()
    }
    
    func submitApprovalRejectionRequest() async {
        var action: [String: Any] = [:]
        let approvalDict = approvals[selectedApprovalIndex ?? 0]
        if submitClicked {
            action = [
                "actionType": "Submit",
                "contextId": approvalDict.id ?? EMPTY,
                "comments": enterCommentTxtFld?.text ?? EMPTY,
                "contextActorId": approvalDict.actorId ?? EMPTY,
                "processDefinitionNameOrId": approvalDict.processInstance?.processDefinition?.name ?? EMPTY,
                "skipEntryCriteria": "true"
            ]
        } else {
            action = [
                "actionType": "Reject",
                "contextId": approvalDict.id ?? EMPTY,
                "comments": enterCommentTxtFld?.text ?? EMPTY,
            ]
        }
        
        let approvalPayload: [String: Any] = [
            "requests": [action]
        ]
        let request = RestClient.shared.requestForCreate(withObjectType: "approvals", fields: approvalPayload, apiVersion: nil)
        
        do {
            let response = try await RestClient.shared.send(request: request)
            
            if let resultDict = try response.asJson() as? [String: Any] {
                print("Record created successfully! Response: \(resultDict)")
                if let recordId = resultDict["id"] as? String {
                    print("Created Record ID: \(recordId)")
                    SceneDelegate.getSceneDelegate().window?.makeToast(RECORD_CREATED_SUCCESSFULLY)
                    self.backAction()
                }
            }
        } catch {
            if let restError = error as? NSError, let data = restError.userInfo["data"] as? Data {
                if let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [[String: Any]],
                   let firstError = errorResponse.first,
                   let message = firstError["message"] as? String {
                    print("Salesforce Error Message: \(message)")
                    SceneDelegate.getSceneDelegate().window?.makeToast(message)
                } else {
                    let responseString = String(data: data, encoding: .utf8)
                    print("Salesforce Error Response (raw): \(responseString ?? "Unable to decode")")
                    SceneDelegate.getSceneDelegate().window?.makeToast("An unknown error occurred.")
                }
            } else {
                print("Unexpected error: \(error.localizedDescription)")
                SceneDelegate.getSceneDelegate().window?.makeToast(error.localizedDescription)
            }
        }
    }
    
    @IBAction func submitAction() {
        Task {
            await submitApprovalRejectionRequest()
        }
    }
}

extension ApprovalVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.approvals.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: ApprovalCell = tableView.dequeueReusableCell(withIdentifier: "ApprovalCell", for: indexPath) as! ApprovalCell
        let approvalDict = approvals[indexPath.row]
        cell.submittedLabl?.text = approvalDict.createdBy?.name
        cell.recordIdLabl?.text = approvalDict.processInstance?.targetObject?.name
        let type = approvalDict.processInstance?.targetObject?.type
        if type == "Leave__c" {
            cell.approvalTypeLabl?.text = "Leave"
        } else if type == "Visit__c" {
            cell.approvalTypeLabl?.text = "Visit"
        } else {
            cell.approvalTypeLabl?.text = "Expenses"
        }
        cell.statusLabl?.text = (approvalDict.processInstance?.status)?.uppercased()
        cell.submittedDateLabl?.text = customDateFormatter.formatDateForTasks(approvalDict.createdDate ?? EMPTY)
        cell.rejectBtn?.layer.cornerRadius = 8.0
        cell.approvalBtn?.layer.cornerRadius = 8.0
        cell.delegate = self
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 200
    }
    
    func didTapApprove(for cell: ApprovalCell) {
        guard let indexPath = tableView?.indexPath(for: cell) else { return }
        let approval = approvals[indexPath.row]
        submitClicked = true
        showCustomView()
    }
    
    func didTapReject(for cell: ApprovalCell) {
        guard let indexPath = tableView?.indexPath(for: cell) else { return }
        let approval = approvals[indexPath.row]
        submitClicked = false
        showCustomView()
    }
}

protocol ApprovalCellDelegate: AnyObject {
    func didTapApprove(for cell: ApprovalCell)
    func didTapReject(for cell: ApprovalCell)
}

class ApprovalCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var submittedLabl: UILabel?
    @IBOutlet var recordIdLabl: UILabel?
    @IBOutlet var approvalTypeLabl: UILabel?
    @IBOutlet var submittedDateLabl: UILabel?
    @IBOutlet var statusLabl: UILabel?
    @IBOutlet var rejectBtn: UIButton?
    @IBOutlet var approvalBtn: UIButton?
    weak var delegate: ApprovalCellDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
    
    @IBAction func approveAction(_ sender: UIButton) {
        delegate?.didTapApprove(for: self)
    }
    
    @IBAction func rejectAction(_ sender: UIButton) {
        delegate?.didTapReject(for: self)
    }
}






