//
//  CreateContactVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 13/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class CreateContactVC: UIViewController, UIPickerViewDelegate, UIPickerViewDataSource, UITextViewDelegate {
    @IBOutlet var titleTxtFld: MDCOutlinedTextField?
    @IBOutlet var firstTxtFld: MDCOutlinedTextField?
    @IBOutlet var lastTxtFld: MDCOutlinedTextField?
    @IBOutlet var departmentTxtFld: MDCOutlinedTextField?
    @IBOutlet var phoneFld: MDCOutlinedTextField?
    @IBOutlet var emailTxtFld: MDCOutlinedTextField?
    @IBOutlet var descriptionTxtView: UITextView?
    @IBOutlet var countLbl: UILabel?
    @IBOutlet var submitBtn: UIButton?
    var titleOptions = ["Mr.", "Ms.", "Mrs."]
    var titlePickerView = UIPickerView()
    let characterLimit = 212
    var accountId: String = EMPTY
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestureToDismissKeyboard()
        setupTitlePicker()
        setUpUI()
        
    }
    
    func setupTitlePicker() {
        descriptionTxtView?.delegate = self
        titlePickerView.delegate = self
        titlePickerView.dataSource = self
        titleTxtFld?.inputView = titlePickerView
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .done, target: self, action: #selector(dismissPicker))
        toolbar.setItems([doneButton], animated: true)
        toolbar.isUserInteractionEnabled = true
        titleTxtFld?.inputAccessoryView = toolbar
    }
    
    @objc func dismissPicker() {
        view.endEditing(true)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if let textView = descriptionTxtView?.viewWithTag(101) as? UITextView {
            textView.delegate = self
        }
    }
    
    func setUpUI() {
        submitBtn?.cornerRadius = 25
        submitBtn?.layer.masksToBounds = true
        descriptionTxtView?.dropShadow()
        descriptionTxtView?.placeholder = "Description"
        descriptionTxtView?.textColor = .darkGray
        descriptionTxtView?.textContainerInset = UIEdgeInsets(top: 13, left: 10, bottom: 10, right: 13)
        
        titleTxtFld?.label.text = "Contact Title"
        titleTxtFld?.setOutlineColor(UIColor(red: 224.0 / 255.0, green: 243.0 / 255.0, blue: 236.0 / 255.0, alpha: 1.0), for: .normal)
        titleTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        titleTxtFld?.setNormalLabelColor(UIColor.gray, for: .normal)
        titleTxtFld?.setFloatingLabelColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        titleTxtFld?.setLeadingAssistiveLabelColor(UIColor.systemGray, for: .normal)
        
        firstTxtFld?.label.text = "First Name"
        firstTxtFld?.setOutlineColor(UIColor(red: 224.0 / 255.0, green: 243.0 / 255.0, blue: 236.0 / 255.0, alpha: 1.0), for: .normal)
        firstTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        firstTxtFld?.setNormalLabelColor(UIColor.gray, for: .normal)
        firstTxtFld?.setFloatingLabelColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        firstTxtFld?.setLeadingAssistiveLabelColor(UIColor.systemGray, for: .normal)
        
        lastTxtFld?.label.text = "Last Name"
        lastTxtFld?.setOutlineColor(UIColor(red: 224.0 / 255.0, green: 243.0 / 255.0, blue: 236.0 / 255.0, alpha: 1.0), for: .normal)
        lastTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        lastTxtFld?.setNormalLabelColor(UIColor.gray, for: .normal)
        lastTxtFld?.setFloatingLabelColor(UIColor(red: 64/255.0,
                                                  green: 197/255.0,
                                                  blue: 154/255.0,
                                                  alpha: 1.0), for: .editing)
        lastTxtFld?.setLeadingAssistiveLabelColor(UIColor.systemGray, for: .normal)
        
        departmentTxtFld?.label.text = "Deapartment"
        departmentTxtFld?.setOutlineColor(UIColor(red: 224.0 / 255.0, green: 243.0 / 255.0, blue: 236.0 / 255.0, alpha: 1.0), for: .normal)
        departmentTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        departmentTxtFld?.setNormalLabelColor(UIColor.gray, for: .normal)
        departmentTxtFld?.setFloatingLabelColor(UIColor(red: 64/255.0,
                                                        green: 197/255.0,
                                                        blue: 154/255.0,
                                                        alpha: 1.0), for: .editing)
        departmentTxtFld?.setLeadingAssistiveLabelColor(UIColor.systemGray, for: .normal)
        
        phoneFld?.label.text = "Phone"
        phoneFld?.setOutlineColor(UIColor(red: 224.0 / 255.0, green: 243.0 / 255.0, blue: 236.0 / 255.0, alpha: 1.0), for: .normal)
        phoneFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        phoneFld?.setNormalLabelColor(UIColor.gray, for: .normal)
        phoneFld?.setFloatingLabelColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        phoneFld?.setLeadingAssistiveLabelColor(UIColor.systemGray, for: .normal)
        
        emailTxtFld?.label.text = "Email"
        emailTxtFld?.setOutlineColor(UIColor(red: 224.0 / 255.0, green: 243.0 / 255.0, blue: 236.0 / 255.0, alpha: 1.0), for: .normal)
        emailTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        emailTxtFld?.setNormalLabelColor(UIColor.gray, for: .normal)
        emailTxtFld?.setFloatingLabelColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        emailTxtFld?.setLeadingAssistiveLabelColor(UIColor.systemGray, for: .normal)
    }
    
    func createNewContact() async {
        guard validateInputs() else { return }
        
        let fields: [String: Any] = [
            "AccountId": accountId,
            "OwnerId": Defaults.userId ?? EMPTY,
            "Department": departmentTxtFld?.text ?? EMPTY,
            "Description": descriptionTxtView?.text ?? EMPTY,
            "Email": emailTxtFld?.text ?? EMPTY,
            "FirstName": firstTxtFld?.text ?? EMPTY,
            "LastName": lastTxtFld?.text ?? EMPTY
        ]
        
        print(fields)
        
        let request = RestClient.shared.requestForCreate(withObjectType: "Contact", fields: fields, apiVersion: nil)
        
        do {
            let response = try await RestClient.shared.send(request: request)
            
            if let resultDict = try response.asJson() as? [String: Any] {
                print("Record created successfully! Response: \(resultDict)")
                if let recordId = resultDict["id"] as? String {
                    print("Created Record ID: \(recordId)")
                    SceneDelegate.getSceneDelegate().window?.makeToast(CONTACT_CREATED_SUCCESSFULLY)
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
    
    func validateInputs() -> Bool {
        if (firstTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "First Name is required")
            return false
        }
        
        if (lastTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Last Name is required")
            return false
        }
        
        if (titleTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Please choose contacts first name.")
            return false
        }
        
        if (departmentTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Department is required")
            return false
        }
        
        if (emailTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Email is required")
            return false
        }
        
        if (descriptionTxtView?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Description is required")
            return false
        }
        
        if let mobile = phoneFld?.text, !mobile.isEmpty {
            let mobileRegex = "^[0-9]{10}$"
            if !NSPredicate(format: "SELF MATCHES %@", mobileRegex).evaluate(with: mobile) {
                showValidationAlert(message: "Invalid Mobile Number. Must be 10 digits.")
                return false
            }
        }
        
        if let email = emailTxtFld?.text, !email.isEmpty {
            let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
            if !NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email) {
                showValidationAlert(message: "Invalid Email Address.")
                return false
            }
        }
        
        return true
    }
    
    func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }
    
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return titleOptions.count
    }
    
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return titleOptions[row]
    }
    
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        titleTxtFld?.text = titleOptions[row]
    }
    
    func textViewDidChange(_ textView: UITextView) {
        if textView == descriptionTxtView {
            let size = textView.sizeThatFits(CGSize(width: textView.frame.width, height: CGFloat.greatestFiniteMagnitude))
            textView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.constant = size.height
                }
            }
            let currentCount = textView.text.count
            countLbl?.text = "\(currentCount)"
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
    
    @IBAction func addContactAction() {
        Task {
            await createNewContact()
        }
    }
}
