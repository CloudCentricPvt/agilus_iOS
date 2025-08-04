//
//  CreateCustomerVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 14/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import DropDown
import SalesforceSDKCore

class CreateCustomerVC: UIViewController {
    @IBOutlet var accountnameTxtFld: MDCOutlinedTextField?
    @IBOutlet var parentAccountIdTxtFld: MDCOutlinedTextField?
    @IBOutlet var mobileNoTxtFld: MDCOutlinedTextField?
    @IBOutlet var accountTypeTxtFld: MDCOutlinedTextField?
    @IBOutlet var whatsappNumberTxtFld: MDCOutlinedTextField?
    @IBOutlet var firstNameTxtFld: MDCOutlinedTextField?
    @IBOutlet var LastNameTxtFld: MDCOutlinedTextField?
    @IBOutlet var PANTxtFld: MDCOutlinedTextField?
    @IBOutlet var GSTTxtFld: MDCOutlinedTextField?
    @IBOutlet var paymentTermsTxtFld: MDCOutlinedTextField?
    @IBOutlet var priceBookTxtFld: MDCOutlinedTextField?
    @IBOutlet var zoneTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingStreetTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingCityTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingZipCodeTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingStateTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingCountryTxtFld: MDCOutlinedTextField?
    @IBOutlet var shippingStreetTxtFld: MDCOutlinedTextField?
    @IBOutlet var shippingcityTxtFld: MDCOutlinedTextField?
    @IBOutlet var shippingZipCodeTxtFld: MDCOutlinedTextField?
    @IBOutlet var shippingStateTxtFld: MDCOutlinedTextField?
    @IBOutlet var shippingCountryTxtFld: MDCOutlinedTextField?
    @IBOutlet var descriptionTxtView: UITextView?
    @IBOutlet var isActiveBtn: UIButton?
    @IBOutlet var isPrimaryBtn: UIButton?
    @IBOutlet var isSameAsBillingBtn: UIButton?
    @IBOutlet var countLbl: UILabel?
    @IBOutlet var submitBtn: UIButton?
    var isActiveYes: Bool = false
    var isPrimaryYes: Bool = false
    let priceBookDropDown = DropDown()
    let accountTypekDropDown = DropDown()
    let pamentTermsDropDown = DropDown()
    let parentAccountsDropDown = DropDown()
    let zoneDropDown = DropDown()
    var selectedPassbookId: String? = ""
    var selectedAccountId: String? = ""
    var selectedZoneId: String? = ""
    var passbook: [Passbook] = []
    var zone: [Zone] = []
    var parentAccount: [ParentAccount] = []
    var doctorService = DoctorService()
    var picklistOptionsDict: [String: [(label: String, value: String)]] = [:]
    
    let service = CreateRequestWebService()

    
    var isSameAsBillingYes: Bool = false
    var isActive: Bool = false {
        didSet {
            if isActive {
                isActiveYes = true
                isActiveBtn?.setImage(UIImage(named: "addcheck"), for: UIControl.State.normal)
            } else {
                isActiveYes = false
                isActiveBtn?.setImage(UIImage(named: "uncheck"), for: UIControl.State.normal)
            }
        }
    }
    
    var isPrimary: Bool = false {
        didSet {
            if isPrimary {
                isPrimaryYes = true
                isPrimaryBtn?.setImage(UIImage(named: "addcheck"), for: UIControl.State.normal)
            } else {
                isPrimaryYes = false
                isPrimaryBtn?.setImage(UIImage(named: "uncheck"), for: UIControl.State.normal)
            }
        }
    }
    
    var isSameAsBilling: Bool = false {
        didSet {
            if isSameAsBilling {
                isSameAsBillingYes = true
                shippingStreetTxtFld?.text = billingStreetTxtFld?.text
                shippingcityTxtFld?.text = billingCityTxtFld?.text
                shippingZipCodeTxtFld?.text = billingZipCodeTxtFld?.text
                shippingStateTxtFld?.text = billingStateTxtFld?.text
                shippingCountryTxtFld?.text = billingCountryTxtFld?.text
                isSameAsBillingBtn?.setImage(UIImage(named: "addcheck"), for: UIControl.State.normal)
            } else {
                isSameAsBillingYes = false
                shippingStreetTxtFld?.text = ""
                shippingcityTxtFld?.text = ""
                shippingZipCodeTxtFld?.text = ""
                shippingStateTxtFld?.text = ""
                shippingCountryTxtFld?.text = ""
                isSameAsBillingBtn?.setImage(UIImage(named: "uncheck"), for: UIControl.State.normal)
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestureToDismissKeyboard()
        setupUI()
        getAccountsID()
    }
    
    override func viewWillAppear(_ animated: Bool) {
//        Task {
//            await CreateRequestWebService.shared.fetchPicklistValues(
//                objectName: "Account",
//                fieldNames: ["PI_Payment_Terms__c", "Type"]
//            )
//        }
    }
    
    func getAccountsID() {
//        Utility.getAllParentAccounts { success in
//            DispatchQueue.main.async {
//                if success {
//                    self.parentAccount = GlobalData.allParentAccount
//                }
//            }
//        }
//        Utility.getAllZones { success in
//            if success {
//                self.zone = GlobalData.allZone
//            }
//        }
    }
        
    func setupUI() {
        PANTxtFld?.delegate = self
        zoneTxtFld?.delegate = self
        GSTTxtFld?.delegate = self
        mobileNoTxtFld?.delegate = self
        whatsappNumberTxtFld?.delegate = self
        Utility.getAllPassbook { success in
            if success {
                self.passbook = GlobalData.allPassbook
            }
        }
        
        submitBtn?.layer.cornerRadius = 25.0
        submitBtn?.layer.masksToBounds = true
        
        accountnameTxtFld?.label.text = "Account Name*"
        accountnameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        accountnameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        accountnameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        parentAccountIdTxtFld?.label.text = "Parent Account ID"
        parentAccountIdTxtFld?.setOutlineColor(.darkGray, for: .normal)
        parentAccountIdTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                       green: 197/255.0,
                                                       blue: 154/255.0,
                                                       alpha: 1.0), for: .editing)
        parentAccountIdTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        parentAccountIdTxtFld?.delegate = self
        parentAccountIdTxtFld?.inputView = UIView()
        
        mobileNoTxtFld?.label.text = "Mobile"
        mobileNoTxtFld?.setOutlineColor(.darkGray, for: .normal)
        mobileNoTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        mobileNoTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        accountTypeTxtFld?.label.text = "Account Type"
        accountTypeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        accountTypeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        accountTypeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        accountTypeTxtFld?.delegate = self
        accountTypeTxtFld?.inputView = UIView()
        
        whatsappNumberTxtFld?.label.text = "WhatsApp Number"
        whatsappNumberTxtFld?.setOutlineColor(.darkGray, for: .normal)
        whatsappNumberTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        whatsappNumberTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        firstNameTxtFld?.label.text = "First Name"
        firstNameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        firstNameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        firstNameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        LastNameTxtFld?.label.text = "Last Name"
        LastNameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        LastNameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        LastNameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        PANTxtFld?.label.text = "PAN(ABCDE1234F)"
        PANTxtFld?.setOutlineColor(.darkGray, for: .normal)
        PANTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                           green: 197/255.0,
                                           blue: 154/255.0,
                                           alpha: 1.0), for: .editing)
        PANTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        GSTTxtFld?.label.text = "GST(07ABCDE1234F1Z1)"
        GSTTxtFld?.setOutlineColor(.darkGray, for: .normal)
        GSTTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                           green: 197/255.0,
                                           blue: 154/255.0,
                                           alpha: 1.0), for: .editing)
        GSTTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        paymentTermsTxtFld?.label.text = "Payment Terms"
        paymentTermsTxtFld?.setOutlineColor(.darkGray, for: .normal)
        paymentTermsTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        paymentTermsTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        paymentTermsTxtFld?.delegate = self
        paymentTermsTxtFld?.inputView = UIView()
        
        
        priceBookTxtFld?.label.text = "Price Book"
        priceBookTxtFld?.setOutlineColor(.darkGray, for: .normal)
        priceBookTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        priceBookTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        priceBookTxtFld?.delegate = self
        priceBookTxtFld?.inputView = UIView()
        
        zoneTxtFld?.label.text = "Zone"
        zoneTxtFld?.setOutlineColor(.darkGray, for: .normal)
        zoneTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0), for: .editing)
        zoneTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        zoneTxtFld?.delegate = self
        zoneTxtFld?.inputView = UIView()
        
        billingStreetTxtFld?.label.text = "Billing Street"
        billingStreetTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingStreetTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                     green: 197/255.0,
                                                     blue: 154/255.0,
                                                     alpha: 1.0), for: .editing)
        billingStreetTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingCityTxtFld?.label.text = "Billing City"
        billingCityTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingCityTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        billingCityTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingZipCodeTxtFld?.label.text = "Billing Zip/Postal Code"
        billingZipCodeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingZipCodeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        billingZipCodeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingStateTxtFld?.label.text = "Billing State/Province"
        billingStateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingStateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        billingStateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingCountryTxtFld?.label.text = "Billing Country"
        billingCountryTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingCountryTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        billingCountryTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingStreetTxtFld?.label.text = "Shipping Street"
        shippingStreetTxtFld?.setOutlineColor(.darkGray, for: .normal)
        shippingStreetTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        shippingStreetTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingcityTxtFld?.label.text = "Shipping City"
        shippingcityTxtFld?.setOutlineColor(.darkGray, for: .normal)
        shippingcityTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        shippingcityTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingZipCodeTxtFld?.label.text = "Shipping Zip/Postal Code"
        shippingZipCodeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        shippingZipCodeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                       green: 197/255.0,
                                                       blue: 154/255.0,
                                                       alpha: 1.0), for: .editing)
        shippingZipCodeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingStateTxtFld?.label.text = "Shipping State/Province"
        shippingStateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        shippingStateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                     green: 197/255.0,
                                                     blue: 154/255.0,
                                                     alpha: 1.0), for: .editing)
        shippingStateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingCountryTxtFld?.label.text = "Shipping Country"
        shippingCountryTxtFld?.setOutlineColor(.darkGray, for: .normal)
        shippingCountryTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                       green: 197/255.0,
                                                       blue: 154/255.0,
                                                       alpha: 1.0), for: .editing)
        shippingCountryTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingStreetTxtFld?.addTarget(self, action: #selector(billingFieldChanged), for: .editingChanged)
        billingCityTxtFld?.addTarget(self, action: #selector(billingFieldChanged), for: .editingChanged)
        billingZipCodeTxtFld?.addTarget(self, action: #selector(billingFieldChanged), for: .editingChanged)
        billingStateTxtFld?.addTarget(self, action: #selector(billingFieldChanged), for: .editingChanged)
        billingCountryTxtFld?.addTarget(self, action: #selector(billingFieldChanged), for: .editingChanged)
        
        descriptionTxtView?.borderWidth = 1
        descriptionTxtView?.borderColor = .lightGray
        descriptionTxtView?.layer.cornerRadius = 8.0
        descriptionTxtView?.layer.masksToBounds = true
        
                descriptionTxtView?.text = "descriptions"
                firstNameTxtFld?.text = "sakshi"
                billingCityTxtFld?.text = "billing"
                PANTxtFld?.text = "PQRSE1234S"
                zoneTxtFld?.text = ""
                mobileNoTxtFld?.text = "9350292154"
                shippingCountryTxtFld?.text = ""
                billingZipCodeTxtFld?.text = "123456"
                shippingcityTxtFld?.text = ""
                GSTTxtFld?.text = "27PQRSE1234S1Z5"
                LastNameTxtFld?.text = "last"
                shippingStreetTxtFld?.text = ""
                billingCountryTxtFld?.text = "country"
                billingStreetTxtFld?.text = "street"
                shippingZipCodeTxtFld?.text = ""
                shippingStateTxtFld?.text = ""
                whatsappNumberTxtFld?.text = "9729451698"
                billingStateTxtFld?.text = "state"
    }
    
    @objc func billingFieldChanged() {
        if isSameAsBilling {
            shippingStreetTxtFld?.text = billingStreetTxtFld?.text
            shippingcityTxtFld?.text = billingCityTxtFld?.text
            shippingZipCodeTxtFld?.text = billingZipCodeTxtFld?.text
            shippingStateTxtFld?.text = billingStateTxtFld?.text
            shippingCountryTxtFld?.text = billingCountryTxtFld?.text
        }
    }
        
    func validateInputs() -> Bool {
        if (firstNameTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "First Name is required")
            return false
        }
        
        if (LastNameTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Last Name is required")
            return false
        }
        
        if (accountTypeTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Account Type is required")
            return false
        }
        
        if let pan = PANTxtFld?.text, !pan.isEmpty {
            let panRegex = "[A-Z]{5}[0-9]{4}[A-Z]{1}"
            if !NSPredicate(format: "SELF MATCHES %@", panRegex).evaluate(with: pan.uppercased()) {
                showValidationAlert(message: "Invalid PAN number format")
                return false
            }
        }
        
        if let gst = GSTTxtFld?.text, !gst.isEmpty {
            let gstRegex = "[0-9]{2}[A-Z]{5}[0-9]{4}[A-Z]{1}[1-9A-Z]{1}Z[0-9A-Z]{1}"
            if !NSPredicate(format: "SELF MATCHES %@", gstRegex).evaluate(with: gst.uppercased()) {
                showValidationAlert(message: "Invalid GST number format")
                return false
            }
        }
        
        if let mobile = mobileNoTxtFld?.text, !mobile.isEmpty {
            let mobileRegex = "^[0-9]{10}$"
            if !NSPredicate(format: "SELF MATCHES %@", mobileRegex).evaluate(with: mobile) {
                showValidationAlert(message: "Invalid Mobile Number. Must be 10 digits.")
                return false
            }
        }
        
        if let mobile = whatsappNumberTxtFld?.text, !mobile.isEmpty {
            let mobileRegex = "^[0-9]{10}$"
            if !NSPredicate(format: "SELF MATCHES %@", mobileRegex).evaluate(with: mobile) {
                showValidationAlert(message: "Invalid Mobile Number. Must be 10 digits.")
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
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @IBAction func activeAction(_ sender: UIButton) {
        isActive = !isActive
    }
    
    @IBAction func primaryAction(_ sender: UIButton) {
        isPrimary = !isPrimary
    }
    
    @IBAction func sameAsBilingAction(_ sender: UIButton) {
        isSameAsBilling = !isSameAsBilling
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func submitAction() {
        guard validateInputs() else { return }
        
        let fields: [String: Any] = [
            "Description": descriptionTxtView?.text ?? EMPTY,
            "TX_First_Name__c": firstNameTxtFld?.text ?? EMPTY,
            "BillingCity": billingCityTxtFld?.text ?? EMPTY,
            "GE_Customer_Geolocation__Latitude__s": "",
            "TX_PAN__c": PANTxtFld?.text ?? EMPTY,
            "CB_Is_Active__c": isActiveYes,
            "RE_Zone__c": selectedZoneId ?? "",
            "PI_Payment_Terms__c": paymentTermsTxtFld?.text ?? EMPTY,
            "Name": "EMPTY",
            "Phone": mobileNoTxtFld?.text ?? EMPTY,
            "ShippingCountry": shippingCountryTxtFld?.text ?? EMPTY,
            "BillingPostalCode": billingZipCodeTxtFld?.text ?? EMPTY,
            "ShippingCity": shippingcityTxtFld?.text ?? EMPTY,
            "TX_GST__c": GSTTxtFld?.text ?? EMPTY,
            "ParentId": selectedAccountId ?? EMPTY,
            "TX_Last_Name__c": LastNameTxtFld?.text ?? EMPTY,
            "CB_SameAsBilling__c": isSameAsBilling,
            "ShippingStreet": shippingStreetTxtFld?.text ?? EMPTY,
            "Type": accountTypeTxtFld?.text ?? EMPTY,
            "BillingCountry": billingCountryTxtFld?.text ?? EMPTY,
            "BillingStreet": billingStreetTxtFld?.text ?? EMPTY,
            "RE_Price_Book__c": selectedPassbookId ?? EMPTY,
            "ShippingPostalCode": shippingZipCodeTxtFld?.text ?? EMPTY,
            "ShippingState": shippingStateTxtFld?.text ?? EMPTY,
            "PH_WhatsApp_Number__c": whatsappNumberTxtFld?.text ?? EMPTY,
            "BillingState": billingStateTxtFld?.text ?? EMPTY,
            "GE_Customer_Geolocation__Longitude__s": "",
            "CB_Is_Primary__c": isPrimaryYes
        ]
        Task {
            await service.createRecord(ofType: "Account", withFields: fields, onSuccess: { recordId in
                print("Successfully created record with ID: \(recordId)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(RECORD_CREATED_SUCCESSFULLY)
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
}

extension CreateCustomerVC: UITextFieldDelegate, UITextViewDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        
        if textField == PANTxtFld {
            if updatedText.count > 10 { return false }
            textField.text = updatedText.uppercased()
            return false
        }
        else if textField == GSTTxtFld {
            if updatedText.count > 15 { return false }
            textField.text = updatedText.uppercased()
            return false
        }
        else if textField == mobileNoTxtFld {
            let allowedCharacters = CharacterSet.decimalDigits
            let characterSet = CharacterSet(charactersIn: string)
            if !allowedCharacters.isSuperset(of: characterSet) {
                return false
            }
            return updatedText.count <= 10
        }
        else if textField == whatsappNumberTxtFld {
            let allowedCharacters = CharacterSet.decimalDigits
            let characterSet = CharacterSet(charactersIn: string)
            if !allowedCharacters.isSuperset(of: characterSet) {
                return false
            }
            return updatedText.count <= 10
        }
        
        return true
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == priceBookTxtFld {
            showDropdown()
            return false
        } else if textField == accountTypeTxtFld {
            showDropdownForAccountType()
            return false
        } else if textField == paymentTermsTxtFld {
            showDropdownForPaymentTerms()
            return false
        } else if textField == parentAccountIdTxtFld {
            showParentAccDropdown()
            return false
        } else if textField == zoneTxtFld {
            showZoneDropdown()
            return false
        }
        return true
    }
    
    func showDropdown() {
        let priceBookNames: [String] = passbook.compactMap { $0.name }
        let priceBookIds: [String] = passbook.compactMap { $0.id }
        print("priceBookNames: \(priceBookNames)")
        print("priceBookIds: \(priceBookIds)")
        priceBookDropDown.anchorView = priceBookTxtFld
        priceBookDropDown.dataSource = priceBookNames
        priceBookDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < priceBookIds.count else { return }
            self?.priceBookTxtFld?.text = item
            let selectedId = priceBookIds[index]
            self?.selectedPassbookId = selectedId
            print("Selected PriceBook ID: \(selectedId)")
        }
        priceBookDropDown.show()
    }
    
    func showZoneDropdown() {
        let zoneNames: [String] = zone.compactMap { $0.name }
        let zoneIds: [String] = zone.compactMap { $0.id }
        print("zoneNames: \(zoneNames)")
        print("zoneIds: \(zoneIds)")
        zoneDropDown.anchorView = zoneTxtFld
        zoneDropDown.dataSource = zoneNames
        zoneDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < zoneIds.count else { return }
            self?.zoneTxtFld?.text = item
            let selectedId = zoneIds[index]
            self?.selectedZoneId = selectedId
            print("Selected zoneIds: \(selectedId)")
        }
        zoneDropDown.show()
    }
    
    func showParentAccDropdown() {
        let ParentAccNames: [String] = parentAccount.compactMap { $0.name }
        let ParentAccIds: [String] = parentAccount.compactMap { $0.id }
        print("ParentAccNames: \(ParentAccNames)")
        print("ParentAccIds: \(ParentAccIds)")
        accountTypekDropDown.anchorView = parentAccountIdTxtFld
        accountTypekDropDown.dataSource = ParentAccNames
        accountTypekDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < ParentAccIds.count else { return }
            self?.parentAccountIdTxtFld?.text = item
            let selectedId = ParentAccIds[index]
            self?.selectedAccountId = selectedId
            print("Selected Account ID: \(selectedId)")
        }
        accountTypekDropDown.show()
    }
        
    func showDropdownForAccountType() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["Type"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }

        print("accountLabel: \(accountLabel)")
        print("accountValue: \(accountValue)")

        accountTypekDropDown.anchorView = accountTypeTxtFld
        accountTypekDropDown.dataSource = accountValue
        accountTypekDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.accountTypeTxtFld?.text = item
            let selectedId = accountLabel[index]
//            self?.selectedPicklistValue = selectedId
            print("Selected account Type: \(selectedId)")
        }
        accountTypekDropDown.show()
    }
    
    func showDropdownForPaymentTerms() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["PI_Payment_Terms__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }

        print("PI_Payment_Terms__c Labels: \(accountLabel)")
        print("PI_Payment_Terms__c Values: \(accountValue)")

        pamentTermsDropDown.anchorView = paymentTermsTxtFld
        pamentTermsDropDown.dataSource = accountValue
        pamentTermsDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.paymentTermsTxtFld?.text = item
            let selectedId = accountLabel[index]
//            self?.selectedPicklistValue = selectedId
            print("Selected PI_Payment_Terms__c: \(selectedId)")
        }
        pamentTermsDropDown.show()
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
}
