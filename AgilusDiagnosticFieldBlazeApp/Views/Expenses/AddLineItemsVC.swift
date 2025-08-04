//
//  AddLineItemsVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 30/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore
import DropDown

class AddLineItemsVC: UIViewController {
    @IBOutlet weak var expenseTypeTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var vehicleTypeTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var amountTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var expenseDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var vehicleTypeTxtFldHeight: NSLayoutConstraint?
    @IBOutlet weak var vehicleTypeTxtFldTop: NSLayoutConstraint?
    @IBOutlet weak var textView: UITextView?
    @IBOutlet weak var txtCount: UILabel?
    @IBOutlet weak var img: UIImageView?
    @IBOutlet weak var submitBtn: UIButton?
    var selectedDate: String = ""
    var expenseId: String = ""
    var expenseTypeDropDown = DropDown()
    var vehicleTypeDropdown = DropDown()
    var picklistOptionsDict: [String: [(label: String, value: String)]] = [:]
    var selectedPicklistValue: String?
    let service = CreateRequestWebService()
    let customDateFormatter = CustomDateFormatter()
    var completionaHandler: (String) -> Void = {_ in}
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        vehicleTypeTxtFldHeight?.constant = 0
        vehicleTypeTxtFld?.isHidden = true
        vehicleTypeTxtFldTop?.constant = 0
        addTapGestureToDismissKeyboard()
    }
    
    override func viewWillAppear(_ animated: Bool) {
//        Task {
//            await CreateRequestWebService.shared.fetchPicklistValuess(objectName: "", fieldAPIName: "")(
//                objectName: "Expense_Type__c",
//                fieldNames: ["Expense_Type__c", "Vehicle_Type__c"]
//            )
//        }
    }
    
    func setupUI() {
        expenseDateTxtFld?.label.text = "Expense Date"
        expenseDateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        expenseDateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        expenseDateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        expenseDateTxtFld?.text = selectedDate
        expenseDateTxtFld?.isEnabled = false
        
        amountTxtFld?.label.text = "Amount"
        amountTxtFld?.setOutlineColor(.darkGray, for: .normal)
        amountTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        amountTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        expenseTypeTxtFld?.label.text = "Expense Type"
        expenseTypeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        expenseTypeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        expenseTypeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        expenseTypeTxtFld?.delegate = self
        expenseTypeTxtFld?.inputView = UIView()
        
        vehicleTypeTxtFld?.label.text = "Vehicle Type"
        vehicleTypeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        vehicleTypeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        vehicleTypeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        vehicleTypeTxtFld?.delegate = self
        vehicleTypeTxtFld?.inputView = UIView()
        
        textView?.borderWidth = 1
        textView?.borderColor = .lightGray
        textView?.layer.cornerRadius = 8.0
        textView?.layer.masksToBounds = true
    }
    
    func validateInputs() -> Bool {
        if (expenseTypeTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Expense Type is required")
            return false
        }
        
        if (expenseTypeTxtFld?.text ?? EMPTY == "Travel") {
            if (vehicleTypeTxtFld?.text?.isEmpty ?? true) {
                showValidationAlert(message: "Vehicle Type is required")
                return false
            }
        }
        
        if (amountTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Amount is required")
            return false
        }
        
        if (textView?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Description is required")
            return false
        }
        return true
    }
    
    func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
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
        completionaHandler(EMPTY)
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func submitAction() {
        guard validateInputs() else { return }
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "dd-MM-yyyy"

        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy-MM-dd"

        let dateStringFromTextField = expenseDateTxtFld?.text ?? EMPTY
        var finalDateString = EMPTY

        if let date = inputFormatter.date(from: dateStringFromTextField) {
            finalDateString = outputFormatter.string(from: date)
        }
        
        let fields: [String: Any] = [
            "Expense_Date__c": finalDateString,
            "Expense_Amount__c": amountTxtFld?.text ?? "",
            "Expense_Type__c": expenseTypeTxtFld?.text ?? "",
            "Remark__c": textView?.text ?? "",
            "Vehicle_Type__c": vehicleTypeTxtFld?.text ?? "",
            "OwnerId": Defaults.userId ?? "",
            "Expenses__c": expenseId
        ]
        Task {
            await service.createRecord(ofType: "Expense_Type__c", withFields: fields, onSuccess: { recordId in
                print("Successfully created record with ID: \(recordId)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast("Expense line item added successfully")
                    self.backAction()

                }
            }, onFailure: { errorMessage in
                print("Failed to create record: \(errorMessage)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(errorMessage)
                }
            })
        }
    }
}

extension AddLineItemsVC: UITextFieldDelegate, UITextViewDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == expenseTypeTxtFld {
            showExpenseTypeDropdown()
            return false
        } else if textField == vehicleTypeTxtFld {
            showVehicleTypeDropdown()
            return false
        }
        return true
    }
    
    func showExpenseTypeDropdown() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["Expense_Type__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        
        print("Expense_Type__c Labels: \(accountLabel)")
        print("Expense_Type__c Values: \(accountValue)")
        
        expenseTypeDropDown.anchorView = expenseTypeTxtFld
        expenseTypeDropDown.dataSource = accountValue
        expenseTypeDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.expenseTypeTxtFld?.text = item
            let selectedId = accountLabel[index]
            self?.selectedPicklistValue = selectedId
            print("Selected PI_Payment_Terms__c: \(selectedId)")
            if self?.expenseTypeTxtFld?.text == "Travel" {
                self?.vehicleTypeTxtFldHeight?.constant = 48
                self?.vehicleTypeTxtFld?.isHidden = false
                self?.vehicleTypeTxtFldTop?.constant = 20
            } else {
                self?.vehicleTypeTxtFldHeight?.constant = 0
                self?.vehicleTypeTxtFld?.isHidden = true
                self?.vehicleTypeTxtFldTop?.constant = 0
            }
        }
        expenseTypeDropDown.show()
    }
    
    func showVehicleTypeDropdown() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["Vehicle_Type__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        
        print("Vehicle_Type__c Labels: \(accountLabel)")
        print("Vehicle_Type__c Values: \(accountValue)")
        
        vehicleTypeDropdown.anchorView = vehicleTypeTxtFld
        vehicleTypeDropdown.dataSource = accountValue
        vehicleTypeDropdown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.vehicleTypeTxtFld?.text = item
            let selectedId = accountLabel[index]
            self?.selectedPicklistValue = selectedId
            print("Selected Vehicle_Type__c: \(selectedId)")
        }
        vehicleTypeDropdown.show()
    }
    
    func textViewDidChange(_ textView: UITextView) {
        if textView == textView {
            let size = textView.sizeThatFits(CGSize(width: textView.frame.width, height: CGFloat.greatestFiniteMagnitude))
            textView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.constant = size.height
                }
            }
            let currentCount = textView.text.count
            txtCount?.text = "\(currentCount)"
            if textView.text.isEmpty {
                textView.setPlaceholder("Add Remark")
            } else {
                textView.removePlaceholder()
            }
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let updatedTextLength = currentText.count - range.length + text.count
        return updatedTextLength <= 212
    }
}

