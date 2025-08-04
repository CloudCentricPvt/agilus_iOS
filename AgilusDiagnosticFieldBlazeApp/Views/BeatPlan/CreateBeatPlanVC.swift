//
//  CreateBeatPlanVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import DropDown
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class CreateBeatPlanVC: UIViewController {
    @IBOutlet weak var beatNameTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var customerNameOrPinCodeTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var createBeatPlanBtn: UIButton?
    @IBOutlet var tablview: UITableView?
    @IBOutlet var noDataFoundVw: UIView?
    let dropDown = DropDown()
    let distributorDropDown = DropDown()
    var zoneArr = [Zone]()
    var distributorArr = [Distributor]()
    var doctor: [Doctor] = []
    var selectedDistributorId: String? = ""
    var selectedZoneId: String? = ""
    var zone: Bool = true
    var distributor: Bool = false
    var selectedIndexPaths: Set<Int> = []
    let service = CreateRequestWebService()
    var filteredDoctor: [Doctor] = []
    var isFiltering: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
        Utility.getAllDoctor { status in
            DispatchQueue.main.async {
                print(status)
                self.doctor = GlobalData.allDoctor
                self.tablview?.reloadData()
                if self.doctor.count < 1 {
                    self.noDataFoundVw?.isHidden = false
                    self.tablview?.isHidden = true
                } else {
                    self.noDataFoundVw?.isHidden = true
                    self.tablview?.isHidden = false
                    self.tablview?.reloadData()
                }
            }
        }
        customerNameOrPinCodeTxtFld?.delegate = self
        customerNameOrPinCodeTxtFld?.addTarget(self, action: #selector(textFieldDidChange(_:)), for: .editingChanged)
    }

    @objc func textFieldDidChange(_ textField: UITextField) {
        filterDoctors(by: textField.text ?? "")
    }
    
    func setUpUI() {
        Utility.getAllZones { success in
            if success {
                self.zoneArr = GlobalData.allZone
            }
        }
        Utility.getAllDistributor { success in
            if success {
                self.distributorArr = GlobalData.allDistributor
            }
        }
        createBeatPlanBtn?.cornerRadius = 25
        beatNameTxtFld?.label.text = "Enter Beat Name"
        beatNameTxtFld?.setOutlineColor(.darkGray, for: .normal)
        beatNameTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        beatNameTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        customerNameOrPinCodeTxtFld?.label.text = "Enter Customer name or pincode.."
        customerNameOrPinCodeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        customerNameOrPinCodeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                             green: 197/255.0,
                                                             blue: 154/255.0,
                                                             alpha: 1.0), for: .editing)
        customerNameOrPinCodeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
//        customerNameOrPinCodeTxtFld?.delegate = self
//        customerNameOrPinCodeTxtFld?.inputView = UIView()
        
        addTapGestureToDismissKeyboard()
    }
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func validateInputs() -> Bool {
        if (beatNameTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Beat Name is required")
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
    
    @IBAction func createTaskAction() {
        guard validateInputs() else { return }

        let beatPlanName = beatNameTxtFld?.text ?? "Untitled Plan"

        var assignedCustomerRecords: [[String: Any]] = []
        for (i, index) in selectedIndexPaths.enumerated() {
            let doctorDict = doctor[index]
            let record: [String: Any] = [
                "Account_RE__c": doctorDict.id ?? "",
                "attributes": [
                    "referenceId": "ref_\(i)",
                    "type": "Assigned_Customer__c"
                ]
            ]
            assignedCustomerRecords.append(record)
        }

        let payload: [String: Any] = [
            "records": [
                [
                    "attributes": [
                        "referenceId": "ref1",
                        "type": "Beat_Plan__c"
                    ],
                    "Name": beatPlanName,
                    "Assigned_Customer__r": [
                        "records": assignedCustomerRecords
                    ]
                ]
            ]
        ]

        createCompositeTree(payload: payload, onSuccess: { recordId in
            print("✅ Beat Plan created: \(recordId)")
            DispatchQueue.main.async {
                SceneDelegate.getSceneDelegate().window?.makeToast("Beat Plan created!")
                self.backAction()
            }
        }, onFailure: { error in
            print("❌ Error: \(error)")
            DispatchQueue.main.async {
                SceneDelegate.getSceneDelegate().window?.makeToast("Error: \(error)")
            }
        })
    }
    
    func createCompositeTree(payload: [String: Any],
                                 onSuccess: ((String) -> Void)? = nil,
                                 onFailure: ((String) -> Void)? = nil) {
            
        guard let accessToken = Defaults.accessToken,
                  let instanceUrl = Defaults.instanceUrl else {
                onFailure?("Missing Salesforce credentials")
                return
            }

            let urlString = "\(instanceUrl)/services/data/v52.0/composite/tree/Beat_Plan__c"
            guard let url = URL(string: urlString) else {
                onFailure?("Invalid URL")
                return
            }

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")

            do {
                let jsonData = try JSONSerialization.data(withJSONObject: payload, options: [])
                request.httpBody = jsonData
                print("📦 Payload:\n\(String(data: jsonData, encoding: .utf8) ?? "")")
            } catch {
                onFailure?("Payload serialization failed: \(error.localizedDescription)")
                return
            }

            URLSession.shared.dataTask(with: request) { data, response, error in
                print("📥 Salesforce response received")

                if let error = error {
                    onFailure?("Network error: \(error.localizedDescription)")
                    return
                }

                if let httpResponse = response as? HTTPURLResponse {
                    print("🔁 HTTP Status Code: \(httpResponse.statusCode)")
                }

                guard let data = data else {
                    onFailure?("No data returned")
                    return
                }

                if let responseString = String(data: data, encoding: .utf8) {
                    print("📩 Raw Response:\n\(responseString)")
                }

                do {
                    if let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let hasErrors = json["hasErrors"] as? Bool {
                        if hasErrors {
                            if let results = json["results"] as? [[String: Any]],
                               let errors = results.first?["errors"] as? [[String: Any]],
                               let message = errors.first?["message"] as? String {
                                onFailure?(message)
                            } else {
                                onFailure?("Unknown Salesforce error")
                            }
                        } else if let results = json["results"] as? [[String: Any]],
                                  let first = results.first,
                                  let recordId = first["id"] as? String {
                            onSuccess?(recordId)
                        } else {
                            onFailure?("No record ID returned")
                        }
                    } else {
                        onFailure?("Invalid JSON response")
                    }
                } catch {
                    onFailure?("JSON parsing error: \(error.localizedDescription)")
                }
            }.resume()
        }
}

extension CreateBeatPlanVC: UITextFieldDelegate, UITextViewDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
//        if textField == customerNameOrPinCodeTxtFld {
//            return false
//        }
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if textField == customerNameOrPinCodeTxtFld {
            let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) ?? ""
            
            let allowedCharacters = CharacterSet.decimalDigits
            if string.rangeOfCharacter(from: allowedCharacters.inverted) != nil && !string.isEmpty {
                return false
            }
            
            if currentText.count > 6 {
                return false
            }
            
            filterDoctors(by: currentText)
        }
        return true
    }

    private func filterDoctors(by query: String) {
        if query.isEmpty {
            isFiltering = false
            filteredDoctor = doctor
        } else {
            isFiltering = true
            filteredDoctor = doctor.filter { ($0.billingPostalCode ?? "").contains(query) || ($0.name ?? "").localizedCaseInsensitiveContains(query) }
        }
        tablview?.reloadData()
    }
}

extension CreateBeatPlanVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return isFiltering ? filteredDoctor.count : doctor.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "BeatDoctorCell", for: indexPath) as! BeatDoctorCell
        let doctorDict = isFiltering ? filteredDoctor[indexPath.row] : doctor[indexPath.row]
        cell.nameLabl?.text = doctorDict.name
        cell.pinCodeLabl?.text = doctorDict.billingPostalCode
        cell.addressLbl?.text = "\(doctorDict.billingCity ?? EMPTY), \(doctorDict.billingCountry ?? EMPTY)"
        cell.typeLabl?.text = doctorDict.type__c
        cell.checkBtn?.setImage(UIImage(named: selectedIndexPaths.contains(indexPath.row) ? "addcheck" : "uncheck"), for: .normal)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if selectedIndexPaths.contains(indexPath.row) {
            selectedIndexPaths.remove(indexPath.row)
        } else {
            selectedIndexPaths.insert(indexPath.row)
        }
        tableView.reloadRows(at: [indexPath], with: .automatic)
    }
    
}

class BeatDoctorCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var pinCodeLabl: UILabel?
    @IBOutlet var addressLbl: UILabel?
    @IBOutlet var typeLabl: UILabel?
    @IBOutlet var checkBtn: UIButton?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}

