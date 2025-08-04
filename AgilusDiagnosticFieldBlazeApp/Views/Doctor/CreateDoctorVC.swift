//
//  CreateDoctorVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 25/06/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import DropDown
import SalesforceSDKCore
import CoreLocation

class CreateDoctorVC: UIViewController, CLLocationManagerDelegate {
    @IBOutlet var accountnameTxtFld: MDCOutlinedTextField?
    @IBOutlet var parentIdTxtFld: MDCOutlinedTextField?
    @IBOutlet var clientCodeTxtFld: MDCOutlinedTextField?
    @IBOutlet var genderDropDownImg: UIImageView?
    @IBOutlet var selectGenderTxtFld: MDCOutlinedTextField?
    @IBOutlet var HQTxtFld: MDCOutlinedTextField?
    @IBOutlet var clientCategoryTxtFld: MDCOutlinedTextField?
    @IBOutlet var specializationTxtFld: MDCOutlinedTextField?
    @IBOutlet var specializationDropDownImg: UIImageView?
    @IBOutlet var divisionTxtFld: MDCOutlinedTextField?
    @IBOutlet var divisionDropDownImg: UIImageView?
    @IBOutlet var visitPlanTxtFld: MDCOutlinedTextField?
    @IBOutlet var doctorTCodeTxtFld: MDCOutlinedTextField?
    @IBOutlet var categoryTxtFld: MDCOutlinedTextField?
    @IBOutlet var ccCodeTxtFld: MDCOutlinedTextField?
    @IBOutlet var mobileNumberTxtFld: MDCOutlinedTextField?
    @IBOutlet var emailAddressTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingStreetTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingCityTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingZipCodeTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingStateTxtFld: MDCOutlinedTextField?
    @IBOutlet var billingCountryTxtFld: MDCOutlinedTextField?
    @IBOutlet var selectGenderHeight: NSLayoutConstraint?
    @IBOutlet var divisionHeight: NSLayoutConstraint?
    @IBOutlet var specializatonHeight: NSLayoutConstraint?
    @IBOutlet var categoryHeight: NSLayoutConstraint?
    @IBOutlet var doctorTCodeHeight: NSLayoutConstraint?
    @IBOutlet var ccCodenHeight: NSLayoutConstraint?
    @IBOutlet var doctorBtn: UIButton?
    @IBOutlet var cCBtn: UIButton?
    @IBOutlet var submitBtn: UIButton?
    let accountTypekDropDown = DropDown()
    let genderDropDown = DropDown()
    let HQDropDown = DropDown()
    let clientCategoryDropDown = DropDown()
    let divisionsDropDown = DropDown()
    let specializationDropDown = DropDown()
    let planVisitDropDown = DropDown()
    let categoryDropDown = DropDown()
    let stateDropDown = DropDown()
    let countryDropDown = DropDown()
    var selectedAccountId: String? = ""
    var selectedHQId: String? = ""
    var selectedStateCode: String? = ""
    var selectedCountryCode: String? = ""
    var doctorService = DoctorService()
    var parentAccount: [ParentAccount] = []
    var headQuarters: [HeadQuarters] = []
    var picklistOptionsDict: [String: [(label: String, value: String)]] = [:]
    let service = CreateRequestWebService()
    var isDoctorEnable: Bool = false
    var isCCEnable: Bool = false
    var selectedPicklistValues: [String: String] = [:]
    let locationManager = CLLocationManager()
    var currentLocation: CLLocation?
    var lattitude: Double = 0.0
    var longitude: Double = 0.0
    var isForCreate: Bool = false
    var isForUpdate: Bool = false
    var doctor: Doctor?
    
    var isDoctor: Bool = false {
        didSet {
            if isDoctor {
                isDoctorEnable = true
                isCCEnable = false
                clientCodeTxtFld?.isHidden = false
                genderDropDownImg?.isHidden = false
                selectGenderTxtFld?.isHidden = false
                divisionTxtFld?.isHidden = true
                divisionDropDownImg?.isHidden = true
                specializationTxtFld?.isHidden = false
                specializationDropDownImg?.isHidden = false
                doctorTCodeTxtFld?.isHidden = false
                categoryTxtFld?.isHidden = true
                ccCodeTxtFld?.isHidden = true
                doctorBtn?.setImage(UIImage(named: "fillRadio"), for: UIControl.State.normal)
                cCBtn?.setImage(UIImage(named: "unfillRadio"), for: UIControl.State.normal)
            }
        }
    }
    
    var isCC: Bool = false {
        didSet {
            if isCC {
                isCCEnable = true
                isDoctorEnable = false
                clientCodeTxtFld?.isHidden = true
                selectGenderTxtFld?.isHidden = true
                genderDropDownImg?.isHidden = true
                divisionTxtFld?.isHidden = false
                divisionDropDownImg?.isHidden = false
                specializationTxtFld?.isHidden = true
                specializationDropDownImg?.isHidden = true
                doctorTCodeTxtFld?.isHidden = true
                categoryTxtFld?.isHidden = false
                ccCodeTxtFld?.isHidden = false
                cCBtn?.setImage(UIImage(named: "fillRadio"), for: UIControl.State.normal)
                doctorBtn?.setImage(UIImage(named: "unfillRadio"), for: UIControl.State.normal)
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print(doctor)
        addTapGestureToDismissKeyboard()
        setupUI()
        setupLocation()
    }
    
    @objc func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last {
            self.currentLocation = location
            lattitude = location.coordinate.latitude
            longitude = location.coordinate.longitude
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        Task {
            await CreateRequestWebService.shared.fetchPicklistValues(
                objectName: "Account",
                fieldNames: ["PI_Payment_Terms__c", "PI_Client_Category__c", "PI_Specilization__c", "PI_Visit_Plan__c", "PI_Division__c", "PI_Gender__c", "BillingCountryCode", "State__c"]
            )
        }
        
        Utility.getAllParentAccounts { success in
            DispatchQueue.main.async {
                if success {
                    self.parentAccount = GlobalData.allParentAccount
                    self.parentIdTxtFld?.text = self.parentAccount.first(where: { $0.id == self.doctor?.id})?.name
                }
            }
        }
        
        Utility.getAllHeadQuarters { success in
            DispatchQueue.main.async {
                if success {
                    self.headQuarters = GlobalData.allHeadQuaters
                    self.HQTxtFld?.text = self.headQuarters.first(where: { $0.id == self.doctor?.reHQ__c })?.name
                }
            }
        }
        
        if !isForCreate {
            submitBtn?.isHidden = true
        } else {
            submitBtn?.isHidden = false
        }
        if isForUpdate {
            accountnameTxtFld?.text = doctor?.name
            selectGenderTxtFld?.text = doctor?.gender__c
            clientCategoryTxtFld?.text = doctor?.piClientCategory__c
            clientCodeTxtFld?.text = doctor?.Client_Code__c
            specializationTxtFld?.text = doctor?.piSpecilization__c
            divisionTxtFld?.text = doctor?.piDivision__c
            visitPlanTxtFld?.text = doctor?.piVisitPlan
            doctorTCodeTxtFld?.text = doctor?.doctorTCode__c
            categoryTxtFld?.text = doctor?.type__c
            ccCodeTxtFld?.text = doctor?.type
            mobileNumberTxtFld?.text = doctor?.phMobileNumber__c
            HQTxtFld?.text = doctor?.reHQ__c
            emailAddressTxtFld?.text = doctor?.email__c
            billingStreetTxtFld?.text = doctor?.billingStreet
            billingCityTxtFld?.text = doctor?.billingCity
            billingZipCodeTxtFld?.text = doctor?.billingPostalCode
            billingStateTxtFld?.text = doctor?.billingState
            billingCountryTxtFld?.text = doctor?.billingCountry
            doctorBtn?.isEnabled = false
            cCBtn?.isEnabled = false
            if doctor?.type__c == "Doctor" {
                isDoctor = true
                isDoctorEnable = true
                doctorBtn?.setImage(UIImage(named: "fillRadio"), for: UIControl.State.normal)
                cCBtn?.setImage(UIImage(named: "unfillRadio"), for: UIControl.State.normal)
            } else {
                cCBtn?.setImage(UIImage(named: "fillRadio"), for: UIControl.State.normal)
                doctorBtn?.setImage(UIImage(named: "unfillRadio"), for: UIControl.State.normal)
                isCC = true
                isCCEnable = true
            }
            submitBtn?.setTitle("Update", for: .normal)
        } else {
            isDoctor = true
            isDoctorEnable = true
            submitBtn?.isHidden = false
        }
        
    }
    
    private func setupLocation() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    func setupUI() {
        submitBtn?.layer.cornerRadius = 25.0
        submitBtn?.layer.masksToBounds = true
        
        accountnameTxtFld?.label.text = "Name *"
        accountnameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        accountnameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        accountnameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        clientCodeTxtFld?.label.text = "Client Code *"
        clientCodeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        clientCodeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                  green: 197/255.0,
                                                  blue: 154/255.0,
                                                  alpha: 1.0), for: .editing)
        clientCodeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        parentIdTxtFld?.label.text = "Parent Id"
        parentIdTxtFld?.setOutlineColor(.darkGray, for: .normal)
        parentIdTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        parentIdTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        parentIdTxtFld?.delegate = self
        parentIdTxtFld?.inputView = UIView()
        
        selectGenderTxtFld?.label.text = "Select Gender"
        selectGenderTxtFld?.setOutlineColor(.darkGray, for: .normal)
        selectGenderTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        selectGenderTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        selectGenderTxtFld?.delegate = self
        selectGenderTxtFld?.inputView = UIView()
        
        HQTxtFld?.label.text = "HQ *"
        HQTxtFld?.setOutlineColor(.darkGray, for: .normal)
        HQTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0), for: .editing)
        HQTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        HQTxtFld?.delegate = self
        HQTxtFld?.inputView = UIView()
        
        clientCategoryTxtFld?.label.text = "Client Category *"
        clientCategoryTxtFld?.setOutlineColor(.darkGray, for: .normal)
        clientCategoryTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        clientCategoryTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        clientCategoryTxtFld?.delegate = self
        clientCategoryTxtFld?.inputView = UIView()
        
        divisionTxtFld?.label.text = "Division *"
        divisionTxtFld?.setOutlineColor(.darkGray, for: .normal)
        divisionTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        divisionTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        divisionTxtFld?.delegate = self
        divisionTxtFld?.inputView = UIView()
        
        specializationTxtFld?.label.text = "Specialization *"
        specializationTxtFld?.setOutlineColor(.darkGray, for: .normal)
        specializationTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        specializationTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        specializationTxtFld?.delegate = self
        specializationTxtFld?.inputView = UIView()
        
        visitPlanTxtFld?.label.text = "Plan Frequency *"
        visitPlanTxtFld?.setOutlineColor(.darkGray, for: .normal)
        visitPlanTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        visitPlanTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        visitPlanTxtFld?.delegate = self
        visitPlanTxtFld?.inputView = UIView()
        
        doctorTCodeTxtFld?.label.text = "Doctor T Code *"
        doctorTCodeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        doctorTCodeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        doctorTCodeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        categoryTxtFld?.label.text = "Category"
        categoryTxtFld?.setOutlineColor(.darkGray, for: .normal)
        categoryTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        categoryTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        categoryTxtFld?.delegate = self
        categoryTxtFld?.inputView = UIView()
        
        ccCodeTxtFld?.label.text = "CC Code *"
        ccCodeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        ccCodeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0), for: .editing)
        ccCodeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        mobileNumberTxtFld?.label.text = "Mobile Number *"
        mobileNumberTxtFld?.setOutlineColor(.darkGray, for: .normal)
        mobileNumberTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        mobileNumberTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        emailAddressTxtFld?.label.text = "Email Address"
        emailAddressTxtFld?.setOutlineColor(.darkGray, for: .normal)
        emailAddressTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        emailAddressTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingStreetTxtFld?.label.text = "Street *"
        billingStreetTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingStreetTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                     green: 197/255.0,
                                                     blue: 154/255.0,
                                                     alpha: 1.0), for: .editing)
        billingStreetTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingCityTxtFld?.label.text = "City *"
        billingCityTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingCityTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        billingCityTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingZipCodeTxtFld?.label.text = "Zip/Postal Code *"
        billingZipCodeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingZipCodeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        billingZipCodeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        billingStateTxtFld?.label.text = "State/Province *"
        billingStateTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingStateTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        billingStateTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        billingStateTxtFld?.delegate = self
        billingStateTxtFld?.inputView = UIView()
        
        billingCountryTxtFld?.label.text = "Country *"
        billingCountryTxtFld?.setOutlineColor(.darkGray, for: .normal)
        billingCountryTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        billingCountryTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        billingCountryTxtFld?.delegate = self
        billingCountryTxtFld?.inputView = UIView()
        
        //                descriptionTxtView?.text = "descriptions"
        //                firstNameTxtFld?.text = "sakshi"
        //                billingCityTxtFld?.text = "billing"
        //                PANTxtFld?.text = "PQRSE1234S"
        //                zoneTxtFld?.text = ""
        //                mobileNoTxtFld?.text = "9350292154"
        //                shippingCountryTxtFld?.text = ""
        //                billingZipCodeTxtFld?.text = "123456"
        //                shippingcityTxtFld?.text = ""
        //                GSTTxtFld?.text = "27PQRSE1234S1Z5"
        //                LastNameTxtFld?.text = "last"
        //                shippingStreetTxtFld?.text = ""
        //                billingCountryTxtFld?.text = "country"
        //                billingStreetTxtFld?.text = "street"
        //                shippingZipCodeTxtFld?.text = ""
        //                shippingStateTxtFld?.text = ""
        //                whatsappNumberTxtFld?.text = "9729451698"
        //                billingStateTxtFld?.text = "state"
    }
    
    func validateInputsForSubmission() -> Bool {
        if accountnameTxtFld?.text?.isEmpty ?? true {
            showValidationAlert(message: "Name is required")
            return false
        }
        if isDoctorEnable {
            if selectGenderTxtFld?.text?.isEmpty ?? true {
                showValidationAlert(message: "Gender is required")
                return false
            }
        }
        
        //        if parentIdTxtFld?.text?.isEmpty ?? true {
        //            showValidationAlert(message: "Parent Account is required")
        //            return false
        //        }
        
        if HQTxtFld?.text?.isEmpty ?? true {
            showValidationAlert(message: "HQ is required")
            return false
        }
        
        if isCCEnable {
            if divisionTxtFld?.text?.isEmpty ?? true {
                showValidationAlert(message: "Division is required")
                return false
            }
        }
        
        if isDoctorEnable {
            if specializationTxtFld?.text?.isEmpty ?? true {
                showValidationAlert(message: "Specialization is required")
                return false
            }
        }
        
        if visitPlanTxtFld?.text?.isEmpty ?? true {
            showValidationAlert(message: "Visit Frequency is required")
            return false
        }
        
        if clientCategoryTxtFld?.text?.isEmpty ?? true {
            showValidationAlert(message: "Category is required")
            return false
        }
        
        if isDoctorEnable {
            if doctorTCodeTxtFld?.text?.isEmpty ?? true {
                showValidationAlert(message: "Doctor Code is required")
                return false
            }
        }
        
        if isCCEnable {
            if ccCodeTxtFld?.text?.isEmpty ?? true {
                showValidationAlert(message: "CC Code is required")
                return false
            }
        }
        
        if mobileNumberTxtFld?.text?.isEmpty ?? true {
            showValidationAlert(message: "Mobile Number is required")
            return false
        } else if let mobile = mobileNumberTxtFld?.text, !mobile.isEmpty {
            let mobileRegex = "^[0-9]{10}$"
            if !NSPredicate(format: "SELF MATCHES %@", mobileRegex).evaluate(with: mobile) {
                showValidationAlert(message: "Invalid Mobile Number. Must be 10 digits.")
                return false
            }
        }
        
        //        if let email = emailAddressTxtFld?.text, !email.isEmpty {
        //            let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}"
        //            if !NSPredicate(format: "SELF MATCHES %@", emailRegex).evaluate(with: email) {
        //                showValidationAlert(message: "Invalid Email format")
        //                return false
        //            }
        //        }
        return true
    }
    
    func createDoctorPayload() -> [String: Any] {
        return [
            "Name": accountnameTxtFld?.text ?? "",
            "ParentId": selectedAccountId ?? EMPTY,
            "RE_HQ__c": selectedHQId ?? EMPTY,
            "Client_Code__c": clientCodeTxtFld?.text ?? EMPTY,
            "Geolocation__Latitude__s": lattitude,
            "Geolocation__Longitude__s": longitude,
            "PI_Client_Category__c": clientCategoryTxtFld?.text ?? "",
            "PI_Gender__c": selectGenderTxtFld?.text ?? "",
            "PH_Mobile_Number__c": mobileNumberTxtFld?.text ?? "",
            "PI_Visit_Plan__c": visitPlanTxtFld?.text ?? "",
            "PI_Specilization__c": specializationTxtFld?.text ?? "",
            "BillingStreet": billingStreetTxtFld?.text ?? "",
            "BillingCity": billingCityTxtFld?.text ?? "",
            "BillingPostalCode": billingZipCodeTxtFld?.text ?? "",
//            "BillingState": billingStateTxtFld?.text ?? "",
            "BillingState": "UP",
            "BillingCountry": billingCountryTxtFld?.text ?? "",
            "Email__c": emailAddressTxtFld?.text ?? "",
            "RecordTypeId": "012Il000000YJ8CIAW"
        ]
    }
    
    func createCCPayload() -> [String: Any] {
        return [
            "Name": accountnameTxtFld?.text ?? "",
            "ParentId": selectedAccountId ?? EMPTY,
            "RE_HQ__c": selectedHQId ?? EMPTY,
            "Geolocation__Latitude__s": lattitude,
            "Geolocation__Longitude__s": longitude,
            "PI_Client_Category__c": clientCategoryTxtFld?.text ?? "",
            "PI_Visit_Plan__c": visitPlanTxtFld?.text ?? "",
            "PH_Mobile_Number__c": mobileNumberTxtFld?.text ?? "",
            "CC_Code__c": ccCodeTxtFld?.text ?? "",
            "BillingStreet": billingStreetTxtFld?.text ?? "",
            "BillingCity": billingCityTxtFld?.text ?? "",
            "BillingPostalCode": billingZipCodeTxtFld?.text ?? "",
//            "BillingState": billingStateTxtFld?.text ?? "",
            "BillingState": "UP",
            "BillingCountry": billingCountryTxtFld?.text ?? "",
            "Email__c": emailAddressTxtFld?.text ?? "",
            "RecordTypeId": "012Il000000YJ8HIAW"
        ]
    }
    
    @IBAction func submitAction() {
        guard validateInputsForSubmission() else { return }
        var payload: [String: Any] = [:]
        
        payload = isDoctorEnable ? createDoctorPayload() : createCCPayload()
        
        if isForUpdate {
            guard let accountId = selectedAccountId, !accountId.isEmpty else {
                SceneDelegate.getSceneDelegate().window?.makeToast("Account ID is missing for update")
                return
            }
            
            Task {
                await service.patchRecord(
                    ofType: "Account",
                    recordId: accountId,
                    withFields: payload,
                    onSuccess: {
                        print("✅ Successfully updated record \(accountId)")
                        DispatchQueue.main.async {
                            SceneDelegate.getSceneDelegate().window?.makeToast(RECORD_UPDATED_SUCCESSFULLY)
                            self.backAction()
                        }
                    },
                    onFailure: { errorMessage in
                        print("❌ Failed to update record: \(errorMessage)")
                        DispatchQueue.main.async {
                            SceneDelegate.getSceneDelegate().window?.makeToast(errorMessage)
                        }
                    }
                )
            }
        } else {
            Task {
                await service.createRecord(ofType: "Account", withFields: payload, onSuccess: { recordId in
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
    
    @IBAction func primaryAction(_ sender: UIButton) {
        if sender.tag == 101 {
            isDoctor = true
            isCC = false
        } else if sender.tag == 102 {
            isDoctor = false
            isCC = true
        }
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
}

extension CreateDoctorVC: UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
    
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == parentIdTxtFld {
            showParentAccountDropDown()
            return false
            
        } else if textField == HQTxtFld {
            showHeadQuartersDropDown()
            return false
            
        } else if textField == clientCategoryTxtFld {
            howDropdownForClientcategory()
            return false
            
        } else if textField == specializationTxtFld {
            howDropdownForSpecilization()
            return false
            
        } else if textField == divisionTxtFld {
            howDropdownForDivision()
            return false
            
        } else if textField == visitPlanTxtFld {
            howDropdownForVisitPlan()
            return false
            
        } else if textField == selectGenderTxtFld {
            showGenderDropDown()
            return false
        } else if textField == billingStateTxtFld {
            showStateDropDown()
            return false
        } else if textField == billingCountryTxtFld {
            showCountryDropDown()
            return false
        }
        return true
    }
    
    func howDropdownForClientcategory() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["PI_Client_Category__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("PI_Client_Category__c Labels: \(accountLabel)")
        print("PI_Client_Category__c Values: \(accountValue)")
        clientCategoryDropDown.anchorView = clientCategoryTxtFld
        clientCategoryDropDown.dataSource = accountValue
        clientCategoryDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.clientCategoryTxtFld?.text = item
            let selectedId = accountLabel[index]
            print("Selected PI_Client_Category__c: \(selectedId)")
        }
        clientCategoryDropDown.show()
    }
    
    func howDropdownForDivision() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["PI_Division__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("PI_Division__c Labels: \(accountLabel)")
        print("PI_Division__c Values: \(accountValue)")
        divisionsDropDown.anchorView = divisionTxtFld
        divisionsDropDown.dataSource = accountValue
        divisionsDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.divisionTxtFld?.text = item
            let selectedId = accountLabel[index]
            print("Selected PI_Division__c: \(selectedId)")
        }
        divisionsDropDown.show()
    }
    
    func showParentAccountDropDown() {
        let names = GlobalData.allParentAccount.map { $0.name }
        let ids = GlobalData.allParentAccount.map { $0.id }
        accountTypekDropDown.anchorView = parentIdTxtFld
        accountTypekDropDown.dataSource = names
        accountTypekDropDown.selectionAction = { [weak self] index, item in
            guard index < ids.count else { return }
            self?.parentIdTxtFld?.text = item
            self?.selectedAccountId = ids[index]
            print("✅ Selected Parent Account ID: \(ids[index])")
        }
        accountTypekDropDown.show()
    }
    
    func showHeadQuartersDropDown() {
        let names = GlobalData.allHeadQuaters.map { $0.name }
        let ids = GlobalData.allHeadQuaters.map { $0.id }
        HQDropDown.anchorView = HQTxtFld
        HQDropDown.dataSource = names
        HQDropDown.selectionAction = { [weak self] index, item in
            guard index < ids.count else { return }
            self?.HQTxtFld?.text = item
            self?.selectedHQId = ids[index]
            print("✅ Selected Parent Account ID: \(ids[index])")
        }
        HQDropDown.show()
    }
    
    func howDropdownForSpecilization() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["PI_Specilization__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("PI_Specilization__c Labels: \(accountLabel)")
        print("PI_Specilization__c Values: \(accountValue)")
        specializationDropDown.anchorView = specializationTxtFld
        specializationDropDown.dataSource = accountValue
        specializationDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.specializationTxtFld?.text = item
            let selectedId = accountLabel[index]
            print("Selected PI_Specilization__c: \(selectedId)")
        }
        specializationDropDown.show()
    }
    
    func howDropdownForVisitPlan() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["PI_Visit_Plan__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("Visit_Plan__c Labels: \(accountLabel)")
        print("Visit_Plan__c Values: \(accountValue)")
        planVisitDropDown.anchorView = visitPlanTxtFld
        planVisitDropDown.dataSource = accountValue
        planVisitDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.visitPlanTxtFld?.text = item
            let selectedId = accountLabel[index]
            print("Selected Visit_Plan__c: \(selectedId)")
        }
        planVisitDropDown.show()
    }
    
    func showGenderDropDown() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["PI_Gender__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("PI_Gender__c Labels: \(accountLabel)")
        print("PI_Gender__c Values: \(accountValue)")
        genderDropDown.anchorView = selectGenderTxtFld
        genderDropDown.dataSource = accountValue
        genderDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.selectGenderTxtFld?.text = item
            let selectedId = accountLabel[index]
            print("Selected selectGenderTxtFld: \(selectedId)")
        }
        genderDropDown.show()
    }
    
    func showStateDropDown() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["State__c"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("State__c Labels: \(accountLabel)")
        print("State__c Values: \(accountValue)")
        stateDropDown.anchorView = billingStateTxtFld
        stateDropDown.dataSource = accountLabel
        stateDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountValue.count else { return }
            self?.billingStateTxtFld?.text = item
            self?.selectedStateCode = accountValue[index]
            print("✅ Selected State: \(item) → Code: \(self?.selectedStateCode ?? EMPTY)")
        }
        stateDropDown.show()
    }
    
    func showCountryDropDown() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["BillingCountryCode"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }
        print("BillingCountryCode Labels: \(accountLabel)")
        print("BillingCountryCode Values: \(accountValue)")
        countryDropDown.anchorView = billingCountryTxtFld
        countryDropDown.dataSource = accountLabel
        countryDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountValue.count else { return }
            self?.billingCountryTxtFld?.text = item
            self?.selectedCountryCode = accountValue[index]
            print("✅ Selected Country: \(item) → Code: \(self?.selectedCountryCode ?? EMPTY)")
        }
        countryDropDown.show()
    }
}
