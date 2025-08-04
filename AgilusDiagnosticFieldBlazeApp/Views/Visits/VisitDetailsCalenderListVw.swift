//
//  VisitDetailsCalenderListVw.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 08/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit
import FSCalendar

class VisitDetailsCalenderListVw: UIViewController, FSCalendarDelegate, FSCalendarDataSource, FSCalendarDelegateAppearance {
    @IBOutlet weak var calendar: FSCalendar?
    @IBOutlet weak var listBtn: UIButton?
    @IBOutlet weak var calenderBtn: UIButton?
    @IBOutlet weak var tablview: UITableView?
    @IBOutlet weak var nameLbl: UILabel?
    @IBOutlet var noDataFoundVw: UIView?
    var visitId: String = ""
    var name: String = ""
    var visitList: [VisitModel] = []
    var visitStatusCountByDate: [String: (completed: Int, planned: Int)] = [:]
    var groupedVisits: [String: [VisitModel]] = [:]
    var sortedVisitDates: [String] = []
    var isListViewEnable: Bool = false {
        didSet {
            if isListViewEnable {
                listBtn?.setImage(UIImage(named: "list_selected"), for: .normal)
                calenderBtn?.setImage(UIImage(named: "calender_unselected"), for: .normal)
                tablview?.isHidden = false
                calendar?.isHidden = true
            }
        }
    }
    
    var isCalenderViewEnable: Bool = false {
        didSet {
            if isCalenderViewEnable {
                listBtn?.setImage(UIImage(named: "list_unselected"), for: .normal)
                calenderBtn?.setImage(UIImage(named: "calender_selected"), for: .normal)
                tablview?.isHidden = true
                calendar?.isHidden = false
            }
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tablview?.delegate = self
        tablview?.dataSource = self
        calendar?.register(CustomCalendarCell.self, forCellReuseIdentifier: "customCell")
        calendar?.delegate = self
        calendar?.dataSource = self
        calendar?.scrollEnabled = false
        calendar?.backgroundColor = UIColor(hex: "#F3F3F3")
        calendar?.appearance.titleTodayColor = .systemRed
        isListViewEnable = true
        calendar?.isHidden = true
        nameLbl?.text = name
        Utility.getVisitsByTourPlanId(visitId) { visits in
            self.visitList = visits
            if self.visitList.count > 0 {
                self.populateVisitStatusCountt()
                self.populateVisitStatusCount()
                DispatchQueue.main.async {
                    self.tablview?.isHidden = false
                    self.noDataFoundVw?.isHidden = true
                    self.tablview?.reloadData()
                    self.calendar?.reloadData()
                }
            } else {
                DispatchQueue.main.async {
                    self.tablview?.isHidden = true
                    self.noDataFoundVw?.isHidden = false
                    
                }
            }
        }
    }
    
    func populateVisitStatusCountt() {
        visitStatusCountByDate.removeAll()
        groupedVisits.removeAll()
        
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss.SSSZ"
        inputFormatter.locale = Locale(identifier: "en_US_POSIX")
        
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy-MM-dd"
        
        for visit in visitList {
            guard let fullDateStr = visit.date,
                  let date = inputFormatter.date(from: fullDateStr) else {
                print("Failed to parse date: \(visit.date ?? "nil")")
                continue
            }
            
            let key = outputFormatter.string(from: date)
            
            if groupedVisits[key] == nil {
                groupedVisits[key] = []
            }
            groupedVisits[key]?.append(visit)
            
            // Count for calendar
            var count = visitStatusCountByDate[key] ?? (completed: 0, planned: 0)
            if visit.status?.lowercased() == "planned" {
                count.planned += 1
            } else if visit.status?.lowercased() == "completed" {
                count.completed += 1
            }
            visitStatusCountByDate[key] = count
        }
        
        sortedVisitDates = groupedVisits.keys.sorted()
        print("Grouped visit dates: \(sortedVisitDates)")
    }
    
    func populateVisitStatusCount() {
        visitStatusCountByDate.removeAll()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        for visit in visitList {
            if let dateStr = visit.date?.prefix(10) {
                let key = String(dateStr)
                var current = visitStatusCountByDate[key] ?? (completed: 0, planned: 0)
                
                if visit.status?.lowercased() == "planned" {
                    current.planned += 1
                } else if visit.status?.lowercased() == "completed" {
                    current.completed += 1
                }
                
                visitStatusCountByDate[key] = current
            }
        }
    }
    
    @IBAction func modeAction(_ sender: UIButton) {
        isListViewEnable = false
        isCalenderViewEnable = false
        if sender.tag == 101 {
            isListViewEnable = true
        } else if sender.tag == 102 {
            isCalenderViewEnable = true
        }
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    func calendar(_ calendar: FSCalendar, cellFor date: Date, at position: FSCalendarMonthPosition) -> FSCalendarCell {
        let cell = calendar.dequeueReusableCell(withIdentifier: "customCell", for: date, at: position) as! CustomCalendarCell
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let dateKey = formatter.string(from: date)
        let status = visitStatusCountByDate[dateKey] ?? (completed: 0, planned: 0)
        
        let isToday = Calendar.current.isDateInToday(date)
        
        cell.configure(
            date: date,
            isToday: isToday,
            tourText: "Tours",
            countText: String(format: "%02d / %02d", status.completed, status.planned)
        )
        
        return cell
    }
}

extension VisitDetailsCalenderListVw: UITableViewDataSource, UITableViewDelegate {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return sortedVisitDates.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "VisitViewCell", for: indexPath) as? VisitViewCell else {
            return UITableViewCell()
        }
        
        let dateKey = sortedVisitDates[indexPath.section]
        let visitsForDate = groupedVisits[dateKey] ?? []
        
        var doctorCount = 0
        var ccCount = 0
        var names: [String] = []
        
        for visit in visitsForDate {
            if let name = visit.account?.name {
                names.append(name)
            }
            let type = visit.account?.type?.lowercased()
            if type == "doctor" {
                doctorCount += 1
            } else if type == "cc" {
                ccCount += 1
            }
        }
        
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "dd MMMM (EEEE)"
        
        if let date = inputFormatter.date(from: dateKey) {
            cell.nameLabl?.text = displayFormatter.string(from: date)
        } else {
            cell.nameLabl?.text = dateKey
        }
        cell.doctorTypeLabl?.text = "Doctors: \(doctorCount)"
        cell.ccTypeLbl?.text = "CC: \(ccCount)"
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let dateKey = sortedVisitDates[indexPath.section]
        let visits = groupedVisits[dateKey] ?? []
        
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        
        let displayFormatter = DateFormatter()
        displayFormatter.dateFormat = "dd MMMM (EEEE)"
        
        var formattedDate = dateKey
        if let date = inputFormatter.date(from: dateKey) {
            formattedDate = displayFormatter.string(from: date)
        }
        
        let storyboard = UIStoryboard(name: "Visits", bundle: nil)
        if let vc = storyboard.instantiateViewController(withIdentifier: "AllVisitsListVC") as? AllVisitsListVC {
            vc.visitsForDate = visits
            vc.date = formattedDate
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}

class VisitViewCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var dateLabl: UILabel?
    @IBOutlet var doctorTypeLabl: UILabel?
    @IBOutlet var ccTypeLbl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}

