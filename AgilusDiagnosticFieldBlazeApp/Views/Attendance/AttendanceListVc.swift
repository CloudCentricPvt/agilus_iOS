//
//  AttendanceListVc.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 28/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class AttendanceListVc: UIViewController {
    @IBOutlet weak var startDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var endDateTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var tableView: UITableView?
    @IBOutlet var noDataFoundVw: UIView?
    var expandedIndexPath: IndexPath?
    var startDatePicker = UIDatePicker()
    var endDatePicker = UIDatePicker()
    var attendanceDict: Attendance?
    var attendanceList: [Attendance] = []
    var filteredAttendanceList: [Attendance] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        Utility.getAllAttendance { success in
            if success {
                DispatchQueue.main.async {
                    self.attendanceList = GlobalData.allAttendance
                }
            }
        }
    }
    
    func filterAttendanceByDate() {
        guard let startDateStr = startDateTxtFld?.text,
              let endDateStr = endDateTxtFld?.text else { return }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let startDate = formatter.date(from: startDateStr),
              let endDate = formatter.date(from: endDateStr) else { return }
        
        // Filter attendanceList
        filteredAttendanceList = attendanceList.filter { record in
            if let dateStr = record.date, let recordDate = formatter.date(from: dateStr) {
                return (recordDate >= startDate && recordDate <= endDate)
            }
            return false
        }
        if self.filteredAttendanceList.count > 0 {
            DispatchQueue.main.async {
                self.tableView?.reloadData()
                self.tableView?.isHidden = false
                self.noDataFoundVw?.isHidden = true
            }
        } else {
            DispatchQueue.main.async {
                self.noDataFoundVw?.isHidden = false
                self.tableView?.isHidden = true
            }
        }
    }
    
    func setupUI() {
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
        
        // ✅ Configure Start Date Picker
        startDatePicker.datePickerMode = .date
        startDatePicker.preferredDatePickerStyle = .wheels
        startDatePicker.maximumDate = Date()   // ✅ Do not allow future dates
        startDatePicker.addTarget(self, action: #selector(dateChangedForStart(_:)), for: .valueChanged)
        startDateTxtFld?.inputView = startDatePicker
        
        // ✅ Configure End Date Picker
        endDatePicker.datePickerMode = .date
        endDatePicker.preferredDatePickerStyle = .wheels
        endDatePicker.maximumDate = Date()     // ✅ Do not allow future dates
        endDatePicker.addTarget(self, action: #selector(dateChangedForEnd(_:)), for: .valueChanged)
        endDateTxtFld?.inputView = endDatePicker
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let today = Date()
//        startDatePicker.date = today
        endDatePicker.date = today
//        startDateTxtFld?.text = formatter.string(from: today)
        endDateTxtFld?.text = formatter.string(from: today)
    }
    
    @objc func dateChangedForStart(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        startDateTxtFld?.text = formatter.string(from: sender.date)
        if !(endDateTxtFld?.text?.isEmpty ?? true) {
            filterAttendanceByDate()
        }
    }
    
    @objc func dateChangedForEnd(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let selectedDate = min(sender.date, Date())
        endDateTxtFld?.text = formatter.string(from: selectedDate)
        filterAttendanceByDate()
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
}

extension AttendanceListVc: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredAttendanceList.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "AttendanceCell", for: indexPath) as! AttendanceCell
        
        let record = filteredAttendanceList[indexPath.row]
        
        cell.dateLbl?.text = record.date ?? "-"
        
        let apiFormatter = DateFormatter()
        apiFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        apiFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "hh:mm a"
        
        if let punchIn = record.punchInTime, let date = apiFormatter.date(from: punchIn) {
            cell.punchInLbl?.text = displayFormatter.string(from: date)
        } else {
            cell.punchInLbl?.text = "-"
        }
        
        if let punchOut = record.punchOutTime, let date = apiFormatter.date(from: punchOut) {
            cell.punchOutLbl?.text = displayFormatter.string(from: date)
        } else {
            cell.punchOutLbl?.text = "-"
        }
        
        cell.totalHrsLbl?.text = String(format: "%.2f", record.totalHours)
        
        cell.planTourLbl?.text = String(format: "%.0f", record.planVisit)
        
        cell.completedLbl?.text = String(format: "%.0f", record.actualVisits)
        
        if record.travel == 0 {
            cell.travelLbl?.text = "0 KM"
        } else {
            cell.travelLbl?.text = String(format: "%.1f KM", record.travel)
        }
        
        return cell
    }
    
    private func formatTime(_ isoDate: String) -> String {
           let formatter = DateFormatter()
           formatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
           guard let date = formatter.date(from: isoDate) else { return "-" }
           
           let displayFormatter = DateFormatter()
           displayFormatter.dateFormat = "hh:mm a"
           return displayFormatter.string(from: date)
       }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return expandedIndexPath == indexPath ? 340 : 50
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.beginUpdates()
        if expandedIndexPath == indexPath {
            expandedIndexPath = nil
        } else {
            expandedIndexPath = indexPath
        }
        tableView.endUpdates()
    }
    
}

class AttendanceCell: UITableViewCell {
    @IBOutlet weak var dateLbl: UILabel?
    @IBOutlet weak var punchInLbl: UILabel?
    @IBOutlet weak var punchOutLbl: UILabel?
    @IBOutlet weak var totalHrsLbl: UILabel?
    @IBOutlet weak var planTourLbl: UILabel?
    @IBOutlet weak var completedLbl: UILabel?
    @IBOutlet weak var travelLbl: UILabel?
    @IBOutlet weak var singleVw: UIView?
    @IBOutlet weak var detailVw: UIView?
    @IBOutlet weak var vw: UIView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
