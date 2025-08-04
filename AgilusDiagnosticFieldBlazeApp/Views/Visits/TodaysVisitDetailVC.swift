//
//  TodaysVisitDetailVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 18/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import DropDown
import CoreLocation

class TodaysVisitDetailVC: UIViewController, CLLocationManagerDelegate {
    @IBOutlet var tourDetailVw: UIView?
    @IBOutlet var contactDetailVw: UIView?
    @IBOutlet var instructionsVw: UIView?
    @IBOutlet var lastRemarksVw: UIView?
    @IBOutlet var workingWithEditVw: UIView?
    
    @IBOutlet var seeDocumentBtn: UIButton?
    @IBOutlet var viewPastRemarksBtn: UIButton?
    @IBOutlet var continueBtn: UIButton?
    @IBOutlet var editBtn: UIButton?
    
    @IBOutlet var tourNameLbl: UILabel?
    @IBOutlet var doctorNameLbl: UILabel?
    @IBOutlet var tCodeLbl: UILabel?
    @IBOutlet var beatLbl: UILabel?
    @IBOutlet var workingWithLbl: UILabel?
    
    @IBOutlet var mobileNumberLbl: UILabel?
    @IBOutlet var phoneLbl: UILabel?
    @IBOutlet var emailLbl: UILabel?
    @IBOutlet var addressLbl: UILabel?
    
    @IBOutlet var lastTourLbl: UILabel?
    @IBOutlet var lastRemarksLbl: UILabel?
    
    @IBOutlet var workingInnerVw: UIView?
    @IBOutlet weak var doctorNameTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var workingWithTxtFld: MDCOutlinedTextField?
    @IBOutlet var contBtn: UIButton?
    @IBOutlet var crossBtn: UIButton?
    
    var doctorDetails: Doctor?
    var customerTable = CustomerTable()
    var todaysVisitsTable = TodaysVisitsTable()
    var todaysVisitDict: TodaysVisit?
    var selectedRidingId: String? = ""
    let ridingWithDropDown = DropDown()
    var id: String?
    var usersArr = [UserModel]()
    var locationManager: CLLocationManager?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        doctorDetails = customerTable.getCustomerByIdFun(id: id ?? EMPTY)
        print(doctorDetails)
    }
    
    func setupUI() {
        if let latitude = todaysVisitDict?.checkedInLatitude, latitude != 0 {
            continueBtn?.setTitle("Continue", for: .normal)
        } else {
            continueBtn?.setTitle("Check-In", for: .normal)
        }
        Utility.getAllUser { success in
            if success {
                self.usersArr = GlobalData.allUsers
            }
        }
        tourNameLbl?.text = "Tour Name: \(todaysVisitDict?.name ?? EMPTY)"
        doctorNameLbl?.text = todaysVisitDict?.account?.name
        tCodeLbl?.text = doctorDetails?.doctorTCode__c
        workingWithLbl?.text = todaysVisitDict?.workingWithName
        mobileNumberLbl?.text = todaysVisitDict?.account?.mobileNumber
        phoneLbl?.text = todaysVisitDict?.account?.mobileNumber
        emailLbl?.text = todaysVisitDict?.account?.email
        addressLbl?.text = "\(todaysVisitDict?.account?.billingStreet ?? EMPTY), \(todaysVisitDict?.account?.billingCity ?? EMPTY), \(todaysVisitDict?.account?.billingState ?? EMPTY), \(todaysVisitDict?.account?.billingPostalCode ?? EMPTY), \(todaysVisitDict?.account?.billingCountry ?? EMPTY)"
        if let dateString = todaysVisitDict?.plannedEndTime {
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
            
            if let date = inputFormatter.date(from: dateString) {
                let dateFormatter = DateFormatter()
                dateFormatter.dateFormat = "MM/dd/yyyy"
                let dateTxt = dateFormatter.string(from: date)
                
                let timeFormatter = DateFormatter()
                timeFormatter.dateFormat = "hh:mm:ss a"
                let timeTxt = timeFormatter.string(from: date)
                
                lastTourLbl?.text = "\(dateTxt) | \(timeTxt)"
            } else {
                print("❌ Failed to parse date string.")
                lastTourLbl?.text = "-"
            }
        }
        lastRemarksLbl?.text = todaysVisitDict?.comments
        //        tourNameLbl?.text = ""
        //        tourNameLbl?.text = ""
        //        tourNameLbl?.text = ""
        //        tourNameLbl?.text = ""
        //        tourNameLbl?.text = ""
        tourDetailVw?.cornerRadius = 8
        tourDetailVw?.borderWidth = 1
        tourDetailVw?.borderColor = .gray
        
        contactDetailVw?.cornerRadius = 8
        contactDetailVw?.borderWidth = 1
        contactDetailVw?.borderColor = .gray
        
        instructionsVw?.cornerRadius = 8
        instructionsVw?.borderWidth = 1
        instructionsVw?.borderColor = .gray
        
        lastRemarksVw?.cornerRadius = 8
        lastRemarksVw?.borderWidth = 1
        lastRemarksVw?.borderColor = .gray
        
        continueBtn?.cornerRadius = 20
        editBtn?.cornerRadius = 20
        contBtn?.cornerRadius = 20
        
        seeDocumentBtn?.cornerRadius = 8
        seeDocumentBtn?.borderWidth = 1
        seeDocumentBtn?.borderColor = .gray
        
        viewPastRemarksBtn?.cornerRadius = 8
        viewPastRemarksBtn?.borderWidth = 1
        viewPastRemarksBtn?.borderColor = .gray
        
        workingInnerVw?.cornerRadius = 20
        workingInnerVw?.backgroundColor = .white
        crossBtn?.cornerRadius = 15
        
        doctorNameTxtFld?.label.text = "Search Doctor/CC"
        doctorNameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        doctorNameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                  green: 197/255.0,
                                                  blue: 154/255.0,
                                                  alpha: 1.0), for: .editing)
        doctorNameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        doctorNameTxtFld?.delegate = self
        doctorNameTxtFld?.inputView = UIView()
        
        workingWithTxtFld?.label.text = "Riding along with 1(Optional)"
        workingWithTxtFld?.setOutlineColor(.darkGray, for: .normal)
        workingWithTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0), for: .editing)
        workingWithTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        workingWithTxtFld?.delegate = self
        workingWithTxtFld?.inputView = UIView()
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func editAction() {
        doctorNameTxtFld?.text = todaysVisitDict?.account?.name
        doctorNameTxtFld?.isEnabled = false
        
        guard let workingWithEditVw = workingWithEditVw else { return }
        
        workingWithEditVw.backgroundColor = UIColor.black.withAlphaComponent(0.4)
        workingWithEditVw.translatesAutoresizingMaskIntoConstraints = false
        
        self.view.addSubview(workingWithEditVw)
        
        NSLayoutConstraint.activate([
            workingWithEditVw.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            workingWithEditVw.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            workingWithEditVw.topAnchor.constraint(equalTo: self.view.topAnchor),
            workingWithEditVw.bottomAnchor.constraint(equalTo: self.view.bottomAnchor)
        ])
    }
    
    @IBAction func checkInAction() {
        guard let buttonTitle = continueBtn?.titleLabel?.text else { return }

        if buttonTitle == "Continue" {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Visits", bundle: storyboardBundle)
            let uploadVC = storyboard.instantiateViewController(withIdentifier: "UploadDocumentVC") as! UploadDocumentVC
            uploadVC.todaysVisitDict = todaysVisitDict
            self.navigationController?.pushViewController(uploadVC, animated: true)

        } else if buttonTitle == "Check-In" {
            locationManager = CLLocationManager()
            locationManager?.delegate = self
            locationManager?.desiredAccuracy = kCLLocationAccuracyBest
            locationManager?.requestWhenInUseAuthorization()
            locationManager?.startUpdatingLocation()
        }
    }
    
    @IBAction func crossAction() {
        workingWithEditVw?.removeFromSuperview()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        locationManager?.stopUpdatingLocation()
        
        let currentLatitude = location.coordinate.latitude
        let currentLongitude = location.coordinate.longitude
        
        if let checkedLat = todaysVisitDict?.checkedInLatitude,
           let checkedLon = todaysVisitDict?.checkedInLongitude,
           checkedLat != 0, checkedLon != 0 {
            showAlert(title: "Already Checked-In", message: "You have already checked in for this visit.")
            return
        }
        
        let currentLocation = CLLocation(latitude: currentLatitude, longitude: currentLongitude)
        
        if let visitLat = todaysVisitDict?.account?.latitude,
           let visitLon = todaysVisitDict?.account?.longitude {
            
            let visitLocation = CLLocation(latitude: visitLat, longitude: visitLon)
            let distance = currentLocation.distance(from: visitLocation)
            
            if distance > 300 {
                showAlert(title: "Check-In Restricted", message: "You are more than 300 meters away from the visit location.")
                return
            }
        } else {
            print("⚠️ Visit location not found → proceeding with check-in without distance validation.")
        }
        
        let formatter = ISO8601DateFormatter()
        let currentTime = formatter.string(from: Date())
        
        guard let visitId = todaysVisitDict?.id else {
            print("❌ No visit ID found")
            return
        }
        
        let roundedLatitude = Double(String(format: "%.7f", currentLatitude)) ?? currentLatitude
        let roundedLongitude = abs(Double(String(format: "%.7f", currentLongitude)) ?? currentLongitude)
        Task {
            await CreateRequestWebService.shared.patchRecord(
                ofType: "Visit__c",
                recordId: visitId,
                withFields: [
                    "Planned_Start_Time__c": currentTime,
                    "CheckedInLatitude__c": roundedLatitude,
                    "CheckedInLongitude__c": roundedLongitude,
                    "Status__c": "In Progress",
                    "Account1__c": todaysVisitDict?.account?.id ?? ""
                ],
                onSuccess: {
                    DispatchQueue.main.async {
                        self.showAlert(title: "Success", message: "You have been checked in.")
                        self.setupUI()
                    }
                },
                onFailure: { errorMessage in
                    DispatchQueue.main.async {
                        self.showAlert(title: "Error", message: errorMessage)
                    }
                }
            )
        }
    }
    
    func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        self.present(alert, animated: true)
    }
    
    func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @IBAction func continueAction() {
        if (workingWithTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Working with whom is required")
            return
        }
        guard let visitId = todaysVisitDict?.account?.id else {
            print("❌ No visit ID found")
            return
        }
        let workingWith = workingWithTxtFld?.text
        
        let success = todaysVisitsTable.updateVisitWorkingWthWhome(id: visitId, isWorking: workingWith ?? EMPTY)
        
        if success {
            print("✅ Check-in saved successfully.")
            showAlert(with: "Success", message: "You have been checked in.")
            DispatchQueue.main.async {
                self.setupUI()
                self.crossAction()
            }
            
        } else {
            showAlert(with: "Error", message: "Check-in failed.")
        }
    }
}

extension TodaysVisitDetailVC: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == workingWithTxtFld {
            showRidingAlongDropdown()
            return false
        }
        return true
    }
    
    func showRidingAlongDropdown() {
        let usersArrNames: [String] = usersArr.compactMap { $0.name }
        let usersArrIds: [String] = usersArr.compactMap { $0.id }
        print("usersArrNames: \(usersArrNames)")
        print("beatPlanIds: \(usersArrIds)")
        ridingWithDropDown.anchorView = workingWithTxtFld
        ridingWithDropDown.dataSource = usersArrNames
        ridingWithDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < usersArrIds.count else { return }
            self?.workingWithTxtFld?.text = item
            let selectedId = usersArrIds[index]
            self?.selectedRidingId = selectedId
            print("Selected selectedRidingId: \(selectedId)")
        }
        ridingWithDropDown.show()
    }
}
