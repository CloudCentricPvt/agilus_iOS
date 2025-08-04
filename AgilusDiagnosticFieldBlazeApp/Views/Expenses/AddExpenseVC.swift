//
//  AddExpenseVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 29/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class AddExpenseVC: UIViewController {
    @IBOutlet var tableView: UITableView?
    @IBOutlet var noDataFoundVw: UIView?
    var startDate: String?
    var endDate: String?
    var visitID: String?
    var allDates: [Date] = []
    var startDateObj: Date?
    var endDateObj: Date?
    var expenseId : String = ""
    var expenseLineItem: ExpenseLineItem?
    var customDateFormatter = CustomDateFormatter()
    var completionaHandler: (String) -> Void = {_ in}
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        print("Raw startDate: \(startDate ?? "nil")")
        print("Raw endDate: \(endDate ?? "nil")")
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        formatter.timeZone = TimeZone(abbreviation: "UTC")
        
        if let startStr = startDate?.trimmingCharacters(in: .whitespacesAndNewlines),
           let endStr = endDate?.trimmingCharacters(in: .whitespacesAndNewlines),
           let start = formatter.date(from: startStr),
           let end = formatter.date(from: endStr) {
            
            print("Parsed startDate (UTC): \(start)")
            print("Parsed endDate (UTC): \(end)")
            
            startDateObj = start
            endDateObj = end
            allDates = getDatesBetween(startDate: start, endDate: end)
        }
        
        if allDates.count > 0 {
            tableView?.reloadData()
            noDataFoundVw?.isHidden = true
        } else {
            tableView?.isHidden = true
            noDataFoundVw?.isHidden = false
        }
    }
    
    func getDatesBetween(startDate: Date, endDate: Date) -> [Date] {
        var dates: [Date] = []
        var currentDate = startDate
        let calendar = Calendar.current
        
        while currentDate <= endDate {
            dates.append(currentDate)
            guard let nextDate = calendar.date(byAdding: .day, value: 1, to: currentDate) else {
                break
            }
            currentDate = nextDate
        }
        return dates
    }
    
    @IBAction func backAction() {
        completionaHandler(EMPTY)
        self.navigationController?.popViewController(animated: true)
    }
}

extension AddExpenseVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return allDates.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "AddExpensesCell", for: indexPath) as? AddExpensesCell else {
            return UITableViewCell()
        }
        print(allDates)
        let date = allDates[indexPath.row]
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMM yyyy"
        cell.dateLbl?.text = formatter.string(from: date)
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let date = allDates[indexPath.row]
        let formatter = DateFormatter()
        formatter.dateFormat = "dd-MM-yyyy"
        formatter.timeZone = TimeZone(abbreviation: "UTC")
        let formattedDate = formatter.string(from: date)
        
        let storyboard = UIStoryboard(name: "Visits", bundle: .main)
        let detailVC = storyboard.instantiateViewController(withIdentifier: "CreateVisitsPlanVC") as! CreateVisitsPlanVC
        detailVC.selectedDate = formattedDate
        detailVC.visitId = visitID ?? EMPTY
//        detailVC.expenseId = expenseId
//        detailVC.completionaHandler = { refresh in
//            self.backAction()
//        }
        self.navigationController?.pushViewController(detailVC, animated: true)
    }
}

class AddExpensesCell: UITableViewCell {
    @IBOutlet var dateLbl: UILabel?
    @IBOutlet var addImgVw: UIImageView?
    @IBOutlet var vw: UIView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
