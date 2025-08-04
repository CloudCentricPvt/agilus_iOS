//
//  CreateTourPlanVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 02/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class CreateTourPlanVC: UIViewController {
    @IBOutlet weak var tourPlanNameTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var startDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var endDateTxtFld: MDCOutlinedTextField?
    @IBOutlet var createTaskBtn: UIButton?
    var createRequestWebService = CreateRequestWebService()
    var startDatePicker = UIDatePicker()
    var endDatePicker = UIDatePicker()
    let service = CreateRequestWebService()
    var isFromUpdate: Bool = false
    var todaysVisitDict: TodaysVisit?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
    }
    
    func setUpUI() {
        
        createTaskBtn?.cornerRadius = 25
        tourPlanNameTxtFld?.label.text = "Tour Plan Name"
        tourPlanNameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        tourPlanNameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        tourPlanNameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        tourPlanNameTxtFld?.text = Defaults.userName
        
        
        startDateTxtFld?.label.text = "Start Date"
        startDateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        startDateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        startDateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        endDateTxtFld?.label.text = "End Date"
        endDateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        endDateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                               green: 197/255.0,
                                               blue: 154/255.0,
                                               alpha: 1.0), for: .editing)
        
        addTapGestureToDismissKeyboard()
        startDatePicker.datePickerMode = .date
        startDatePicker.preferredDatePickerStyle = .wheels
        startDatePicker.addTarget(self, action: #selector(dateChangedForStart(_:)), for: .valueChanged)
        startDateTxtFld?.inputView = startDatePicker
        
        endDatePicker.datePickerMode = .date
        endDatePicker.preferredDatePickerStyle = .wheels
        endDatePicker.addTarget(self, action: #selector(dateChangedForEnd(_:)), for: .valueChanged)
        endDateTxtFld?.inputView = endDatePicker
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
        guard validateInputs() else { return }
        
        let startDate = startDateTxtFld?.text ?? ""
        let endDate = endDateTxtFld?.text ?? ""
        let userName = Defaults.userName ?? EMPTY
        var name = ""
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MM-yyyy"
        if let date = dateFormatter.date(from: startDate) {
            let monthYearFormatter = DateFormatter()
            monthYearFormatter.dateFormat = "MMMM yyyy"
            let monthYear = monthYearFormatter.string(from: date)
            name = "\(userName) (\(monthYear))"
        } else {
            name = "\(userName) (\(startDate) \(endDate))"
        }
        
        let payload: [String: Any] = [
            "Visit_Plan_Start_Date__c": startDate,
            "Name": name,
            "Visit_Plan_End_Date__c": endDate,
            "Approval_Status__c": "Draft"
        ]
        print("Payload to send: \(payload)")
        Task {
            await service.createRecord(ofType: "Visit_Plan__c", withFields: payload, onSuccess: { recordId in
                print("Successfully created record with ID: \(recordId)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(RECORD_CREATED_SUCCESSFULLY)
                    let storyboardBundle = Bundle.main
                    let storyboard = UIStoryboard(name: "Expenses", bundle: storyboardBundle)
                    let addExpenseVC = storyboard.instantiateViewController(withIdentifier: "AddExpenseVC") as! AddExpenseVC
                    addExpenseVC.startDate = self.startDateTxtFld?.text
                    addExpenseVC.endDate = self.endDateTxtFld?.text
                    addExpenseVC.visitID = recordId
                    addExpenseVC.completionaHandler = { refreshTableView in
                        self.setUpUI()
                    }
                    self.navigationController?.pushViewController(addExpenseVC, animated: true)
                }
                
            },
                                       onFailure: { errorMessage in
                print("Failed to create record: \(errorMessage)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(errorMessage)
                }
            }
            )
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
