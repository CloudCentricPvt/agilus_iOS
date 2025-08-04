//
//  UpdateTourPlanVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 24/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore
import DropDown


class UpdateTourPlanVC: UIViewController {
    @IBOutlet weak var visitNameTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var startDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var endDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var doctorNameTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var deliveryDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var visitStatusTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var commentTxtFld: UITextView?
    @IBOutlet var createTaskBtn: UIButton?
    var createRequestWebService = CreateRequestWebService()
    var startDatePicker = UIDatePicker()
    let service = CreateRequestWebService()
    var isFromUpdate: Bool = false
    var todaysVisitDict: TodaysVisit?
    var deliveryDatePicker = UIDatePicker()
    let formatter = DateFormatter()
    let visitStatusDropDown = DropDown()
    var completionaHandler: (String) -> Void = {_ in}
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        Task {
            await CreateRequestWebService.shared.fetchPicklistValues(
                objectName: "Visit__c",
                fieldNames: ["Status__c"]
            )
        }
    }
    
    func setUpUI() {
        commentTxtFld?.borderWidth = 1
        commentTxtFld?.borderColor = .black
        commentTxtFld?.cornerRadius = 8
        createTaskBtn?.cornerRadius = 25
        visitNameTxtFld?.label.text = "Visit Name"
        visitNameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        visitNameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        visitNameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        visitNameTxtFld?.text = todaysVisitDict?.name
        visitNameTxtFld?.isEnabled = false
        
        startDateTxtFld?.label.text = "Start Date"
        startDateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        startDateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        startDateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        startDateTxtFld?.text = todaysVisitDict?.plannedStartDate
        
        endDateTxtFld?.label.text = "End Date"
        endDateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        endDateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        startDateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        if let dateString = todaysVisitDict?.plannedEndTime {
            print("Date string: \(dateString)")

            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ssZ"

            if let date = formatter.date(from: dateString) {
                let displayFormatter = DateFormatter()
                displayFormatter.dateFormat = "dd MMM yyyy, hh:mm a"
                endDateTxtFld?.text = displayFormatter.string(from: date)
            } else {
                print("❌ Date format mismatch!")
                endDateTxtFld?.text = "-"
            }
        } else {
            print("❌ plannedStartDate is nil")
            endDateTxtFld?.text = "-"
        }
        
        doctorNameTxtFld?.label.text = "Doctor Name"
        doctorNameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        doctorNameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        doctorNameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        doctorNameTxtFld?.text = todaysVisitDict?.account?.name
        doctorNameTxtFld?.isEnabled = false
        
        deliveryDateTxtFld?.label.text = "Delivery Date"
        deliveryDateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        deliveryDateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        deliveryDateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        deliveryDatePicker.datePickerMode = .date
        deliveryDatePicker.preferredDatePickerStyle = .wheels
        deliveryDatePicker.addTarget(self, action: #selector(dateChangedForDelivery(_:)), for: .valueChanged)
        deliveryDateTxtFld?.inputView = deliveryDatePicker

        formatter.dateFormat = "yyyy-MM-dd"
        let currentDateString = formatter.string(from: Date())
        deliveryDateTxtFld?.text = currentDateString
        
        visitStatusTxtFld?.label.text = "Visit Status"
        visitStatusTxtFld?.setOutlineColor(.darkGray, for: .normal)
        visitStatusTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        visitStatusTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        visitStatusTxtFld?.text = todaysVisitDict?.status
        
        addTapGestureToDismissKeyboard()
        startDatePicker.datePickerMode = .date
        startDatePicker.preferredDatePickerStyle = .wheels
        startDatePicker.addTarget(self, action: #selector(dateChangedForStart(_:)), for: .valueChanged)
        startDateTxtFld?.inputView = startDatePicker
    }
    
    @objc func dateChangedForDelivery(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        deliveryDateTxtFld?.text = formatter.string(from: sender.date)
    }
    
    @objc func dateChangedForStart(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let selectedDateString = formatter.string(from: sender.date)
        startDateTxtFld?.text = selectedDateString
    }
    
    @objc func dateChangedForEnd(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let selectedDateString = formatter.string(from: sender.date)
        endDateTxtFld?.text = selectedDateString
    }
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @IBAction func createTaskAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Expenses", bundle: storyboardBundle)
        let addExpenseVC = storyboard.instantiateViewController(withIdentifier: "AddExpenseVC") as! AddExpenseVC
        addExpenseVC.startDate = startDateTxtFld?.text
        addExpenseVC.endDate = endDateTxtFld?.text
        addExpenseVC.completionaHandler = { refreshTableView in
            self.setUpUI()
        }
        self.navigationController?.pushViewController(addExpenseVC, animated: true)
    }
    
    func validateInputs() -> Bool {
        if (startDateTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Task title is required")
            return false
        }
        
        if (endDateTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Task priority is required")
            return false
        }
        return true
    }
    
    @IBAction func submitAction() {
//        guard validateInputs() else { return }
        
        let visitDate = deliveryDateTxtFld?.text ?? ""
        let accountId = todaysVisitDict?.account?.id ?? ""
        let comments = commentTxtFld?.text ?? ""
        let status = visitStatusTxtFld?.text ?? ""
        
        var formattedEndTime = ""
        
        if let deliveryDateStr = deliveryDateTxtFld?.text {
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = "yyyy-MM-dd"
            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
            
            if let date = inputFormatter.date(from: deliveryDateStr) {
                let outputFormatter = DateFormatter()
                outputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSXXX"
                outputFormatter.timeZone = TimeZone(secondsFromGMT: 19800) // +05:30
                
                // Set fixed time 10:30:00 on selected date
                var calendar = Calendar.current
                calendar.timeZone = TimeZone(secondsFromGMT: 19800)!
                var dateComponents = calendar.dateComponents([.year, .month, .day], from: date)
                dateComponents.hour = 10
                dateComponents.minute = 30
                dateComponents.second = 0
                
                if let fullDate = calendar.date(from: dateComponents) {
                    formattedEndTime = outputFormatter.string(from: fullDate)
                    print("✅ Formatted delivery date for submission: \(formattedEndTime)")
                }
            }
        }
        
        let payload: [String: Any] = [
            "Comments__c": comments,
            "Account1__c": accountId,
            "Status__c": status,
            "Planned_End_Time__c": formattedEndTime // ✅ Using the correct format
        ]
        
        guard let recordId = todaysVisitDict?.id else {
            print("❌ Missing record ID for update.")
            return
        }
        
        print("Payload to send for update: \(payload)")
        
        Task {
            await service.updateRecord(objectType: "Visit__c", recordId: recordId, fields: payload, onSuccess: { updatedId in
                print("✅ Successfully updated record with ID: \(updatedId)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast("Visit Updated Successfully")
                    self.completionaHandler(EMPTY)
                    self.navigationController?.popViewController(animated: true)
                }
            }, onFailure: { errorMessage in
                print("❌ Failed to update record: \(errorMessage)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(errorMessage)
                }
            })
        }
    }
    
    func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
}
extension UpdateTourPlanVC: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == visitStatusTxtFld {
            visitStatusDropDownMethod()
            return false
        }
        return true
    }
    
    func visitStatusDropDownMethod() {
        let allOptions = CreateRequestWebService.shared.picklistOptionsDict["Status__c"] ?? []

        let filteredOptions = allOptions.filter { option in
            let labelLowercased = option.label.lowercased()
            return labelLowercased == "cancelled" || labelLowercased == "rescheduled"
        }

        let accountLabel = filteredOptions.map { $0.label }
        let accountValue = filteredOptions.map { $0.value }

        print("Filtered Status__c Labels: \(accountLabel)")
        print("Filtered Status__c Values: \(accountValue)")

        visitStatusDropDown.anchorView = visitStatusTxtFld
        visitStatusDropDown.dataSource = accountValue
        visitStatusDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.visitStatusTxtFld?.text = item
            let selectedId = accountLabel[index]
            print("Selected Status__c: \(selectedId)")
        }
        visitStatusDropDown.show()
    }
}

extension UpdateTourPlanVC: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView == textView {
            let size = textView.sizeThatFits(CGSize(width: textView.frame.width, height: CGFloat.greatestFiniteMagnitude))
            textView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.constant = size.height
                }
            }
            let currentCount = textView.text.count
//            textCount?.text = "\(currentCount)"
            if textView.text.isEmpty {
                textView.setPlaceholder("Write your Comment here...")
            } else {
                textView.removePlaceholder()
            }
        }
    }
    
//    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
//        let currentText = textView.text ?? ""
//        let updatedTextLength = currentText.count - range.length + text.count
//        return updatedTextLength <= totalText
//    }
    
}

