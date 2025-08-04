//
//  CreateVisitsPlanVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 28/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import DropDown
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class CreateVisitsPlanVC: UIViewController {
    @IBOutlet var selectedDatetxtFld: MDCOutlinedTextField?
    @IBOutlet var searchDoctorCCtxtFld: MDCOutlinedTextField?
    @IBOutlet var searchBeatPlantxtFld: MDCOutlinedTextField?
    @IBOutlet var ridingAlongWithtxtFld: MDCOutlinedTextField?
    @IBOutlet weak var tableViewHeightConstraint: NSLayoutConstraint?
    @IBOutlet var tablview: UITableView?
    @IBOutlet var agendaTextView: UITextView?
    @IBOutlet var textCount: UILabel?
    @IBOutlet var zoneTxtFldHeight: NSLayoutConstraint?
    @IBOutlet var customeTxtFldHeight: NSLayoutConstraint?
    @IBOutlet var beatplanTxtFldHeight: NSLayoutConstraint?
    @IBOutlet weak var labelTopToTextField: NSLayoutConstraint?
    @IBOutlet weak var labelTopToSecondTextField: NSLayoutConstraint?
    @IBOutlet var beatPlanImgView: UIImageView?
    @IBOutlet var doctorCCImgView: UIImageView?
    @IBOutlet var beatWiseBtn: UIButton?
    @IBOutlet var individualBtn: UIButton?
    @IBOutlet var createVisitBtn: UIButton?
    let beatDropDown = DropDown()
    let doctorCCDropDown = DropDown()
    let ridingWithDropDown = DropDown()
    var customerArr = [Doctor]()
    var usersArr = [UserModel]()
    var beatPlanArr = [BeatPlan]()
    var beatPlanByID = BeatPlan(dict: [:])
    let service = CreateRequestWebService()
    var selectedBeatId: String? = ""
    var selectedDoctorCCId: String? = ""
    var selectedRidingId: String? = ""
    let datePicker = UIDatePicker()
    var selectedDate: String = ""
    var visitId: String = ""
    var totalText = 1000
    var selectedIndexPaths: Set<Int> = []
    
    var isBeatWiseEnabled: Bool = false {
        didSet {
            if isBeatWiseEnabled {
                tableViewHeightConstraint?.constant = 0
                tablview?.isHidden = true
                isIndividualEnabled = false
                isBeatWiseEnabled = true
                searchBeatPlantxtFld?.isHidden = false
                beatPlanImgView?.isHidden = false
                doctorCCImgView?.isHidden = true
                searchDoctorCCtxtFld?.isHidden = true
                beatplanTxtFldHeight?.constant = 45
                customeTxtFldHeight?.constant = 0
                labelTopToTextField?.constant = 57
                beatWiseBtn?.setImage(UIImage(named: "circle_selected"), for: .normal)
                individualBtn?.setImage(UIImage(named: "circle_unselect"), for: .normal)
                beatWiseBtn?.tintColor = UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0)
            }
        }
    }
    
    var isIndividualEnabled: Bool = true {
        didSet {
            if isIndividualEnabled {
                tableViewHeightConstraint?.constant = 0
                tablview?.isHidden = true
                isBeatWiseEnabled = false
                isIndividualEnabled = true
                beatplanTxtFldHeight?.constant = 0
                customeTxtFldHeight?.constant = 45
                searchBeatPlantxtFld?.isHidden = true
                beatPlanImgView?.isHidden = true
                doctorCCImgView?.isHidden = false
                searchDoctorCCtxtFld?.isHidden = false
                labelTopToTextField?.constant = 12
                beatWiseBtn?.setImage(UIImage(named: "circle_unselect"), for: .normal)
                individualBtn?.setImage(UIImage(named: "circle_selected"), for: .normal)
                individualBtn?.tintColor = UIColor(red: 64/255.0,
                                                   green: 197/255.0,
                                                   blue: 154/255.0,
                                                   alpha: 1.0)
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
        tablview?.isScrollEnabled = false
        tablview?.rowHeight = UITableView.automaticDimension
        tablview?.estimatedRowHeight = 44
        tableViewHeightConstraint?.constant = 0
        tablview?.isHidden = true
    }
    
    func setUpUI() {
        tablview?.isScrollEnabled = false
        createVisitBtn?.cornerRadius = 25
        searchBeatPlantxtFld?.isHidden = false
        beatPlanImgView?.isHidden = false
        doctorCCImgView?.isHidden = true
        searchDoctorCCtxtFld?.isHidden = true
        individualBtn?.setImage(UIImage(named: "circle_selected"), for: .normal)
        isIndividualEnabled = true
        beatWiseBtn?.setImage(UIImage(named: "circle_unselect"), for: .normal)
        isBeatWiseEnabled = false
        
        Utility.getAllBeatPlan { success in
            if success {
                self.beatPlanArr = GlobalData.allBeatPlan
            }
        }
        
        Utility.getAllDoctor { success in
            if success {
                self.customerArr = GlobalData.allDoctor
            }
        }
        
        Utility.getAllUser { success in
            if success {
                self.usersArr = GlobalData.allUsers
            }
        }
        
        createVisitBtn?.cornerRadius = 25
        searchBeatPlantxtFld?.label.text = "Select Beat"
        searchBeatPlantxtFld?.setOutlineColor(.darkGray, for: .normal)
        searchBeatPlantxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        searchBeatPlantxtFld?.translatesAutoresizingMaskIntoConstraints = false
        searchBeatPlantxtFld?.delegate = self
        searchBeatPlantxtFld?.inputView = UIView()
        
        selectedDatetxtFld?.label.text = "Selected Date"
        selectedDatetxtFld?.setOutlineColor(.darkGray, for: .normal)
        selectedDatetxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0), for: .editing)
        selectedDatetxtFld?.translatesAutoresizingMaskIntoConstraints = false
        selectedDatetxtFld?.text = selectedDate
        selectedDatetxtFld?.isEnabled = false
        
        searchDoctorCCtxtFld?.label.text = "Search Doctor/CC"
        searchDoctorCCtxtFld?.setOutlineColor(.darkGray, for: .normal)
        searchDoctorCCtxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        searchDoctorCCtxtFld?.translatesAutoresizingMaskIntoConstraints = false
        searchDoctorCCtxtFld?.delegate = self
        searchDoctorCCtxtFld?.inputView = UIView()
        
        ridingAlongWithtxtFld?.label.text = "Riding along with 1(Optional)"
        ridingAlongWithtxtFld?.setOutlineColor(.darkGray, for: .normal)
        ridingAlongWithtxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                       green: 197/255.0,
                                                       blue: 154/255.0,
                                                       alpha: 1.0), for: .editing)
        ridingAlongWithtxtFld?.translatesAutoresizingMaskIntoConstraints = false
        ridingAlongWithtxtFld?.delegate = self
        ridingAlongWithtxtFld?.inputView = UIView()
        
        agendaTextView?.borderWidth = 1
        agendaTextView?.borderColor = .black
        agendaTextView?.cornerRadius = 8
        
        addTapGestureToDismissKeyboard()
    }
    
    func updateTableViewHeight() {
        guard let tableView = tablview else { return }
        let rowHeight = tableView.rowHeight
        let totalRows = beatPlanByID.assignedCustomers.count
        let totalHeight = rowHeight * CGFloat(totalRows)
        
        self.tableViewHeightConstraint?.constant = totalHeight
        self.view.layoutIfNeeded()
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
    
    @IBAction func typeAction( _ sender : UIButton) {
        switch sender.tag {
        case 101:
            isBeatWiseEnabled = !isBeatWiseEnabled
        case 102:
            isIndividualEnabled = !isIndividualEnabled
        default:
            break
        }
    }
    
    func generateVisitPayload() -> [String: Any] {
        var records: [[String: Any]] = []
        var Date__c: String?
        
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "dd-MM-yyyy"
        inputFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        if let date = inputFormatter.date(from: selectedDate) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "yyyy-MM-dd"
            outputFormatter.timeZone = TimeZone(secondsFromGMT: 0)
            let formattedDate = outputFormatter.string(from: date)
            
            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "HH:mm:ss"
            timeFormatter.timeZone = TimeZone(secondsFromGMT: 0)
            let timeOnly = timeFormatter.string(from: Date())
            
            if let fullDateTime = createDateTimeString(dateString: formattedDate, time: timeOnly) {
                Date__c = fullDateTime
                print("✅ Final Date__c: \(Date__c!)")
            }
        }
        for (i, index) in selectedIndexPaths.enumerated() {
            let doctorObj = beatPlanByID.assignedCustomers[index]
            let record: [String: Any] = [
                "Planned_Start_Time__c": "",
                "Planned_End_Time__c": "",
                "Visit_Plans__c": visitId,
                "OwnerId": Defaults.userId ?? EMPTY,
                "Account1__c": doctorObj.account?.id ?? EMPTY,
                "Comments__c": agendaTextView?.text ?? "",
                "Visit_Participant_1__c": selectedRidingId ?? "",
                "Date__c": Date__c ?? EMPTY,
                "attributes": [
                    "type": "Visit__c",
                    "referenceId": "ref_\(i+1)"
                ]
            ]
            records.append(record)
        }
        return ["records": records]
    }
    
    @IBAction func createRequest() {
        var fields: [String: Any] = [:]
        var Date__c: String?
        
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "dd-MM-yyyy"
        inputFormatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        if let date = inputFormatter.date(from: selectedDate) {
            let outputFormatter = DateFormatter()
            outputFormatter.dateFormat = "yyyy-MM-dd"
            outputFormatter.timeZone = TimeZone(secondsFromGMT: 0)
            let formattedDate = outputFormatter.string(from: date)
            
            let timeFormatter = DateFormatter()
            timeFormatter.dateFormat = "HH:mm:ss"
            timeFormatter.timeZone = TimeZone(secondsFromGMT: 0)
            let timeOnly = timeFormatter.string(from: Date())
            
            if let fullDateTime = createDateTimeString(dateString: formattedDate, time: timeOnly) {
                Date__c = fullDateTime
                print("✅ Final Date__c: \(Date__c!)")
            }
        }
        if isIndividualEnabled {
            fields = [
                "Planned_Start_Time__c": "",
                "Visit_Plans__c": visitId,
                "OwnerId": Defaults.userId ?? EMPTY,
                "Account1__c": selectedDoctorCCId ?? EMPTY,
                "Comments__c": agendaTextView?.text ?? EMPTY,
                "Date__c": Date__c ?? EMPTY,
                "Planned_End_Time__c": "",
                "Visit_Participant_1__c": selectedRidingId ?? EMPTY
            ]
            
            Task {
                await self.service.createRecord(ofType: "Visit__c", withFields: fields, onSuccess: { recordId in
                    print("Successfully created record with ID: \(recordId)")
                    DispatchQueue.main.async {
                        SceneDelegate.getSceneDelegate().window?.makeToast(VISIT_SUCCESSFULLY)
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
            
        } else if isBeatWiseEnabled {
            let payload = generateVisitPayload()
            createCompositeTree(payload: payload, onSuccess: { recordId in
                print("✅ Beat Plan created: \(recordId)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(VISIT_SUCCESSFULLY)
                    self.backAction()
                }
            }, onFailure: { error in
                print("❌ Error: \(error)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast("Error: \(error)")
                }
            })
        }
    }
    
    func createDateTimeString(dateString: String, time: String) -> String? {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        dateFormatter.timeZone = TimeZone(secondsFromGMT: 0)

        let combined = "\(dateString) \(time)"
        guard let combinedDate = dateFormatter.date(from: combined) else {
            return nil
        }

        let isoFormatter = ISO8601DateFormatter()
        isoFormatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        isoFormatter.timeZone = TimeZone(secondsFromGMT: 0)

        return isoFormatter.string(from: combinedDate)
    }
    
    func createCompositeTree(payload: [String: Any],
                                 onSuccess: ((String) -> Void)? = nil,
                                 onFailure: ((String) -> Void)? = nil) {
            
        guard let accessToken = Defaults.accessToken,
                  let instanceUrl = Defaults.instanceUrl else {
                onFailure?("Missing Salesforce credentials")
                return
            }

            let urlString = "\(instanceUrl)/services/data/v52.0/composite/tree/Visit__c"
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
    
    
    func updateTableViewHeightDynamically(cellHeight: CGFloat = 100) {
        guard let tableView = tablview else { return }

        let totalRows = beatPlanByID.assignedCustomers.count
        let totalHeight = CGFloat(totalRows) * cellHeight + 60
        

        UIView.animate(withDuration: 0.25) {
            self.tableViewHeightConstraint?.constant = totalHeight
            self.view.layoutIfNeeded()
        }
    }
}

extension CreateVisitsPlanVC: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == searchBeatPlantxtFld {
            showBeatDropdown()
            return false
        } else if textField == searchDoctorCCtxtFld {
            showDoctorCCDropdown()
            return false
        } else if textField == ridingAlongWithtxtFld {
            showRidingAlongDropdown()
            return false
        }
        return true
    }
    
    func showBeatDropdown() {
        let beatNames = self.beatPlanArr.compactMap { $0.name }
        let beatIds = self.beatPlanArr.compactMap { $0.id }
        print("Beat Names: \(beatNames)")
        print("Beat IDs: \(beatIds)")
        
        DispatchQueue.main.async {
            self.beatDropDown.anchorView = self.searchBeatPlantxtFld
            self.beatDropDown.dataSource = beatNames
            
            self.beatDropDown.selectionAction = { [weak self] index, item in
                guard let self = self, index < beatIds.count else { return }
                
                let selectedId = beatIds[index]
                self.searchBeatPlantxtFld?.text = item
                self.selectedBeatId = selectedId
                
                print("Selected selectedBeatId: \(selectedId)")
                DispatchQueue.main.async {
                    if let matchedBeatPlan = self.beatPlanArr.first(where: { $0.id == selectedId }) {
                        self.beatPlanByID = matchedBeatPlan
                        let count = matchedBeatPlan.assignedCustomers.count
                        
                        if count > 0 {
                            self.tablview?.isHidden = false
                            self.tablview?.reloadData()
                            self.updateTableViewHeightDynamically(cellHeight: 88)
                        } else {
                            self.tablview?.isHidden = true
                            self.tableViewHeightConstraint?.constant = 0
                        }
                    }
                }
            }
            self.beatDropDown.show()
        }
    }
    
    func showDoctorCCDropdown() {
        let customerNames: [String] = customerArr.compactMap { $0.name }
        let customerIds: [String] = customerArr.compactMap { $0.id }
        print("customerNames: \(customerNames)")
        print("customerIds: \(customerIds)")
        doctorCCDropDown.anchorView = searchDoctorCCtxtFld
        doctorCCDropDown.dataSource = customerNames
        doctorCCDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < customerIds.count else { return }
            self?.searchDoctorCCtxtFld?.text = item
            let selectedId = customerIds[index]
            self?.selectedDoctorCCId = selectedId
            print("Selected selectedDoctorCCId: \(selectedId)")
        }
        doctorCCDropDown.show()
    }
    
    func showRidingAlongDropdown() {
        let usersArrNames: [String] = usersArr.compactMap { $0.name }
        let usersArrIds: [String] = usersArr.compactMap { $0.id }
        print("usersArrNames: \(usersArrNames)")
        print("beatPlanIds: \(usersArrIds)")
        ridingWithDropDown.anchorView = ridingAlongWithtxtFld
        ridingWithDropDown.dataSource = usersArrNames
        ridingWithDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < usersArrIds.count else { return }
            self?.ridingAlongWithtxtFld?.text = item
            let selectedId = usersArrIds[index]
            self?.selectedRidingId = selectedId
            print("Selected selectedRidingId: \(selectedId)")
        }
        ridingWithDropDown.show()
    }
}

extension CreateVisitsPlanVC: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView == textView {
            let size = textView.sizeThatFits(CGSize(width: textView.frame.width, height: CGFloat.greatestFiniteMagnitude))
            textView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.constant = size.height
                }
            }
            let currentCount = textView.text.count
            textCount?.text = "\(currentCount)"
            if textView.text.isEmpty {
                textView.setPlaceholder("Write your notes here...")
            } else {
                textView.removePlaceholder()
            }
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let updatedTextLength = currentText.count - range.length + text.count
        return updatedTextLength <= totalText
    }
    
}

extension CreateVisitsPlanVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return beatPlanByID.assignedCustomers.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: BeatCell = tableView.dequeueReusableCell(withIdentifier: "BeatCell", for: indexPath) as! BeatCell
        let doctorDict = beatPlanByID.assignedCustomers[indexPath.row]
        cell.nameLabl?.text = doctorDict.account?.name
        cell.addressLbl?.text = ""
        cell.typeLabl?.text = doctorDict.account?.type
        if selectedIndexPaths.contains(indexPath.row) {
            cell.checkBtn?.setImage(UIImage(named: "addcheck"), for: .normal)
        } else {
            cell.checkBtn?.setImage(UIImage(named: "uncheck"), for: .normal)
        }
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
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 120
    }
}

class BeatCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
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




