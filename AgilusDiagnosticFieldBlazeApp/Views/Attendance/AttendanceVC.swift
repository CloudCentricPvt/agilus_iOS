//
//  AttendanceVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 28/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore
import FSCalendar

class AttendanceVC: UIViewController, UITextFieldDelegate, FSCalendarDelegate, FSCalendarDataSource, FSCalendarDelegateAppearance {
    @IBOutlet weak var serachMemberTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var calendar: FSCalendar?
    @IBOutlet weak var disclaimerView: UIView?
    @IBOutlet weak var crossBtn: UIButton?
    @IBOutlet weak var okBtn: UIButton?
    @IBOutlet weak var customViewBtn: UIButton?
    @IBOutlet weak var punchInLbl: UILabel?
    @IBOutlet weak var punchOutLbl: UILabel?
    @IBOutlet weak var totalHrsLbl: UILabel?
    @IBOutlet weak var planTourLbl: UILabel?
    @IBOutlet weak var completedLbl: UILabel?
    @IBOutlet weak var travelLbl: UILabel?
    @IBOutlet weak var pinkBallImagVw: UIImageView?
    var attendanceDict: Attendance?
    var attendanceList: [Attendance] = []
    var holidayDict: Holiday?
    var holidayList: [Holiday] = []
    var attendanceDates: Set<Date> = []
    var holidayDates: Set<Date> = []
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        calendar?.delegate = self
        calendar?.dataSource = self
        pinkBallImagVw?.layer.cornerRadius = 10
        setUpUI()
        configureCalendar()
        Utility.getAllAttendance { success in
            if success {
                DispatchQueue.main.async {
                    self.attendanceList = GlobalData.allAttendance
                    self.extractAttendanceDates()
                    self.calendar?.reloadData()
                }
            }
        }
        Utility.getAllHoliday { success in
            if success {
                DispatchQueue.main.async {
                    self.holidayList = GlobalData.allHolidays
                    self.extractHolidayDates()
                    self.calendar?.reloadData()
                }
            }
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        calendar?.frame.size.height = 3 * 300
    }
    
    func configureCalendar() {
        crossBtn?.cornerRadius = 15
        okBtn?.cornerRadius = 22.5
        customViewBtn?.cornerRadius = 22.5
        calendar?.delegate = self
        calendar?.dataSource = self
        calendar?.scrollDirection = .horizontal
        calendar?.scope = .month
        calendar?.placeholderType = .fillHeadTail
        calendar?.clipsToBounds = true
        calendar?.backgroundColor = UIColor(hex: "#F3F3F3")
        calendar?.scrollEnabled = true
        calendar?.appearance.titleDefaultColor = .black
        calendar?.appearance.weekdayTextColor = .darkGray
        calendar?.appearance.headerTitleColor = .black
        calendar?.appearance.todayColor = UIColor(hex: "#31AAEF")
        calendar?.appearance.selectionColor = UIColor(hex: "#FF2DF9")
        calendar?.appearance.borderRadius = 0.4
    }
    
    func minimumDate(for calendar: FSCalendar) -> Date {
        return Calendar.current.date(byAdding: .month, value: -2, to: Date())!
    }
    
    func maximumDate(for calendar: FSCalendar) -> Date {
        return Date()
    }
        
    func extractAttendanceDates() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0) 

        attendanceDates.removeAll()
        for attendance in attendanceList {
            if let dateStr = attendance.date,
               let dateObj = formatter.date(from: dateStr) {
                // ✅ Normalize to start of the day
                let normalizedDate = Calendar.current.startOfDay(for: dateObj)
                attendanceDates.insert(normalizedDate)
            }
        }
    }
    
    func extractHolidayDates() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        holidayDates.removeAll()
        
        for holiday in holidayList {
            let dateStr = holiday.date
            if let dateObj = formatter.date(from: dateStr) {
                let normalizedDate = Calendar.current.startOfDay(for: dateObj)
                holidayDates.insert(normalizedDate)
            }
        }
    }
    
    func setUpUI() {
        serachMemberTxtFld?.label.text = "Search Member"
        serachMemberTxtFld?.setOutlineColor(.darkGray, for: .normal)
        serachMemberTxtFld?.setOutlineColor(UIColor(red: 64/255.0, green: 197/255.0, blue: 154/255.0, alpha: 1.0), for: .editing)
        serachMemberTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        serachMemberTxtFld?.delegate = self
        serachMemberTxtFld?.inputView = UIView()
    }
    
    func calendar(_ calendar: FSCalendar,
                  appearance: FSCalendarAppearance,
                  fillDefaultColorFor date: Date) -> UIColor? {
        
        let normalizedDate = Calendar.current.startOfDay(for: date)
        let today = Calendar.current.startOfDay(for: Date())
        if holidayDates.contains(normalizedDate) {
            return UIColor.red
        } else if attendanceDates.contains(normalizedDate) {
            return UIColor(hex: "#3EC59A")
        } else if normalizedDate == today {
            return UIColor(hex: "#31AAEF")
        }
        return nil
    }
    
    func calendar(_ calendar: FSCalendar,
                  appearance: FSCalendarAppearance,
                  titleDefaultColorFor date: Date) -> UIColor? {
        
        let normalizedDate = Calendar.current.startOfDay(for: date)
        let today = Calendar.current.startOfDay(for: Date())
        if holidayDates.contains(normalizedDate) {
            return .white
        } else if attendanceDates.contains(normalizedDate) || normalizedDate == today {
            return .white
        }
        return .black
    }
    
    func calendar(_ calendar: FSCalendar, didSelect date: Date, at monthPosition: FSCalendarMonthPosition) {
        let selectedDate = Calendar.current.startOfDay(for: date)
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        
        // Filter all attendance records for this date
        let recordsForDate = attendanceList.filter { attendance in
            if let dateStr = attendance.date,
               let attendanceDate = formatter.date(from: dateStr) {
                return Calendar.current.isDate(attendanceDate, inSameDayAs: selectedDate)
            }
            return false
        }
        
        updateUIAccordingToSelectionDate(attendanceListForDate: recordsForDate)
    }
    
    func updateUIAccordingToSelectionDate(attendanceListForDate: [Attendance]) {
        if attendanceListForDate.isEmpty {
            punchInLbl?.text = "-"
            punchOutLbl?.text = "-"
            totalHrsLbl?.text = "0.00"
            planTourLbl?.text = "0"
            completedLbl?.text = "0"
            travelLbl?.text = "0 KM"
            return
        }
        
        // ✅ Formatter to parse ISO datetime from API
        let apiFormatter = DateFormatter()
        apiFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        apiFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        // ✅ Formatter to display in hh:mm a
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "hh:mm a"

        // ✅ Punch In Times
        let punchIns = attendanceListForDate.compactMap { record -> String? in
            guard let punchIn = record.punchInTime,
                  let date = apiFormatter.date(from: punchIn) else { return nil }
            return displayFormatter.string(from: date)
        }

        // ✅ Punch Out Times
        let punchOuts = attendanceListForDate.compactMap { record -> String? in
            guard let punchOut = record.punchOutTime,
                  let date = apiFormatter.date(from: punchOut) else { return nil }
            return displayFormatter.string(from: date)
        }

        // ✅ Set Labels (joining multiple entries with newlines)
        punchInLbl?.text = punchIns.isEmpty ? "-" : punchIns.joined(separator: "\n")
        punchOutLbl?.text = punchOuts.isEmpty ? "-" : punchOuts.joined(separator: "\n")

        totalHrsLbl?.text = attendanceListForDate
            .map { String(format: "%.2f", $0.totalHours) }
            .joined(separator: "\n")

        planTourLbl?.text = attendanceListForDate
            .map { String(format: "%.0f", $0.planVisit) }
            .joined(separator: "\n")

        completedLbl?.text = attendanceListForDate
            .map { String(format: "%.0f", $0.actualVisits) }
            .joined(separator: "\n")

        travelLbl?.text = attendanceListForDate
            .map { String(format: "%.1f KM", $0.travel) }
            .joined(separator: "\n")
    }
    
    @IBAction func crossAction() {
        disclaimerView?.removeFromSuperview()
    }
    
    @IBAction func disclaimerAction() {
        guard let workingWithEditVw = disclaimerView else { return }
        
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
    
    @IBAction func customViewAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Attendance", bundle: storyboardBundle)
        let addExpenseVC = storyboard.instantiateViewController(withIdentifier: "AttendanceListVc") as! AttendanceListVc
        self.navigationController?.pushViewController(addExpenseVC, animated: true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }

}
