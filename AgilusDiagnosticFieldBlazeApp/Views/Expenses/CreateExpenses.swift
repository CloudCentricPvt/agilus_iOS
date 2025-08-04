//
//  CreateExpenses.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class CreateExpenses: UIViewController {
    @IBOutlet weak var startDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var endDateTxtFld: MDCOutlinedTextField?
    @IBOutlet var createTaskBtn: UIButton?
    var createRequestWebService = CreateRequestWebService()
    var startDatePicker = UIDatePicker()
    var endDatePicker = UIDatePicker()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
    }
    
    func setUpUI() {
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
        guard validateInputs() else { return }
        var payload : [String: Any] = [
            "Start_Date__c": startDateTxtFld?.text ?? EMPTY,
            "End_Date__c": endDateTxtFld?.text ?? EMPTY
        ]
        Task {
            await createRequestWebService.createRecord(ofType: "Expenses__c", withFields: payload,onSuccess: { recordId in
                print("Successfully created record with ID: \(recordId)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(EXPENSES_CREATED_SUCCESSFULLY)
                    self.backAction()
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
    
    func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
}
