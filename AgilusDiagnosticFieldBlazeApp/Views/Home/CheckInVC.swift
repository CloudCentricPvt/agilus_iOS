//
//  CheckInVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 04/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import MapKit
import CoreLocation
import SalesforceSDKCore
import DatePicker
import DropDown
import MaterialComponents.MaterialTextControls_OutlinedTextFields

class CheckInVC: UIViewController, CLLocationManagerDelegate {
    @IBOutlet var timeLbl: UILabel?
    @IBOutlet var dateLbl: UILabel?
    @IBOutlet var punchInBtn: UIButton?
    @IBOutlet var timeInLbl: UILabel?
    @IBOutlet var addressLbl: UILabel?
    @IBOutlet var userNameLbl: UILabel?
    @IBOutlet weak var whatDoingTodayTxtFld: MDCOutlinedTextField?
    @IBOutlet var mapView: MKMapView?
    let locationManager = CLLocationManager()
    var currentLocation: CLLocation?
    var punchInTime: String?
    let whatDoingTodayDropDown = DropDown()
    var passbook: [Passbook] = []
    var selectedPicklistValue: String?
    var fetchPickListValues = FetchPickListValues()
    let pickerView = UIPickerView()
    var picklistOptions: [(label: String, value: String)] = []
    var lattitude: Double = 0.0
    var longitude: Double = 0.0
    let service = CreateRequestWebService()
    var userDetails = User(dict: [:])
    var userWebService = UserWebService()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        if let user = UserAccountManager.shared.currentUserAccount {
            let credentials = user.credentials
            print("Access Token::: \(credentials.accessToken ?? "")")
            Defaults.accessToken = credentials.accessToken
            Defaults.refreshToken = credentials.refreshToken
            Defaults.instanceUrl = credentials.instanceUrl?.absoluteString
            Defaults.userId = credentials.userId
            Defaults.domain = credentials.domain
            if let issuedAtDate = credentials.issuedAt {
                let formatter = ISO8601DateFormatter()
                Defaults.issuedAt = formatter.string(from: issuedAtDate)
            }
            Defaults.organizationId = credentials.organizationId ?? ""
        }
        userWebService.fetchCurrentSalesforceUserDetails { error, response, statusCode in
            if statusCode == .success {
                let responseDict = response ?? [:]
                Defaults.userName = responseDict["Name"] as? String
                Defaults.userEmail = responseDict["Email"] as? String
            }
            DispatchQueue.main.async {
                let userName = Defaults.userName ?? EMPTY
                let welcomeText = "Welcome! \(userName)"
                
                let attributedString = NSMutableAttributedString(string: welcomeText)
                
                if let nameRange = welcomeText.range(of: userName) {
                    let nsRange = NSRange(nameRange, in: welcomeText)
                    attributedString.addAttribute(.foregroundColor,
                                                  value: UIColor(hex: "#3EC59A"),
                                                  range: nsRange)
                }
                self.userNameLbl?.attributedText = attributedString
            }
        }
        setupLocation()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        Task {
            await CreateRequestWebService.shared.fetchPicklistValuesForWhatAreYouDoingToday()
        }
        
    }
    
    private func setupLocation() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
        mapView?.showsUserLocation = true
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last {
            self.currentLocation = location
            fetchAddress(from: location)
            lattitude = location.coordinate.latitude
            longitude = location.coordinate.longitude
            let center = CLLocationCoordinate2D(latitude: location.coordinate.latitude, longitude: location.coordinate.longitude)
            let region = MKCoordinateRegion(center: center, latitudinalMeters: 500, longitudinalMeters: 500)
            mapView?.setRegion(region, animated: true)
        }
    }
    
    func fetchAddress(from location: CLLocation) {
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            if let error = error {
                print("Error in reverse geocoding: \(error.localizedDescription)")
                return
            }
            
            guard let placemark = placemarks?.first else {
                print("No placemarks found")
                return
            }
            
            var addressString = ""
            if let locality = placemark.locality {
                addressString += locality + ", "
            }
            if let administrativeArea = placemark.administrativeArea {
                addressString += administrativeArea + ", "
            }
            if let country = placemark.country {
                addressString += country
            }
            self.addressLbl?.text = addressString
            print("Full Address: \(addressString)")
        }
    }

    func navigateToHome() {
        Defaults.isCheckIn = true
        Utility.gotoTabbar()
    }
    
    func setupUI() {
        let now = Date()
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "hh:mm a"
        timeFormatter.amSymbol = "am"
        timeFormatter.pmSymbol = "pm"
        timeLbl?.text = timeFormatter.string(from: now)
        timeInLbl?.text = timeLbl?.text
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "EEEE, dd MMM, yyyy"
        dateLbl?.text = dateFormatter.string(from: now)
        whatDoingTodayTxtFld?.label.text = "What are you doing today?"
        whatDoingTodayTxtFld?.setOutlineColor(.darkGray, for: .normal)
        whatDoingTodayTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        whatDoingTodayTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        whatDoingTodayTxtFld?.delegate = self
        whatDoingTodayTxtFld?.inputView = UIView()
        
        let statusBarView = UIView(frame: UIApplication.shared.statusBarFrame)
        statusBarView.backgroundColor = UIColor(red: 62.0/255.0,
                                                green: 197.0/255.0,
                                                blue: 154.0/255.0,
                                                alpha: 1)
        view.addSubview(statusBarView)
        punchInBtn?.layer.cornerRadius = 22.5
        punchInBtn?.layer.masksToBounds = true
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(doneTapped))
        toolbar.setItems([doneButton], animated: false)
        whatDoingTodayTxtFld?.inputAccessoryView = toolbar
    }

    @objc func doneTapped() {
        whatDoingTodayTxtFld?.resignFirstResponder()
    }
    
    func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    func validateInputs() -> Bool {
        if (whatDoingTodayTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Please choose what are you doing today first. After that you can proceed.")
            return false
        }
        return true
    }
    
    func punchAttendance() async {
        guard validateInputs() else { return }
        let now = Date()
        let dateOnlyFormatter = DateFormatter()
        dateOnlyFormatter.dateFormat = "yyyy-MM-dd"
        let dateTimeFormatter = DateFormatter()
        dateTimeFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
        
        let dateOnly = dateOnlyFormatter.string(from: now)
        let dateTime = dateTimeFormatter.string(from: now)
        Defaults.punchInTime = dateTime
        let payload: [String: Any] = [
            "OwnerId": Defaults.userId ?? "",
            "Employee__c": Defaults.userId ?? "",
            "Date__c": dateOnly,
            "PunchInTime__c": dateTime,
            "PunchIn_Location__Latitude__s": lattitude,
            "PunchIn_Location__Longitude__s": longitude,
            "What_Are_You_Doing_Today__c": selectedPicklistValue ?? ""
        ]
        print("📦 Punch Payload: \(payload)")
        Task {
            await service.createRecord(ofType: "Attendance__c", withFields: payload, onSuccess: { recordId in
                print("Successfully punch In with ID: \(recordId)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(PUNCHIN_SUCCESSFULLY)
                    self.navigateToHome()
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
    
    @IBAction func punchInsAction() {
        Task {
            await punchAttendance()
        }
    }
}

extension CheckInVC: UITextFieldDelegate, UITextViewDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == whatDoingTodayTxtFld {
            showDropdownForWhatToDo()
            return false
        }
        return true
    }
    
    func showDropdownForWhatToDo() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["What_Are_You_Doing_Today__c"] ?? []
        let labels = options.map { $0.label }
        let values = options.map { $0.value }

        whatDoingTodayDropDown.anchorView = whatDoingTodayTxtFld
        whatDoingTodayDropDown.dataSource = labels
        whatDoingTodayDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < values.count else { return }
            self?.whatDoingTodayTxtFld?.text = item
            self?.selectedPicklistValue = values[index]
            print("🎯 Selected: Label = \(item), Value = \(values[index])")
        }
        whatDoingTodayDropDown.show()
    }
}
