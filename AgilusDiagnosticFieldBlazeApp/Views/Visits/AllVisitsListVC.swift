//
//  AllVisitsListVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 10/07/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit

class AllVisitsListVC: UIViewController {
    @IBOutlet weak var tablview: UITableView?
    @IBOutlet weak var nameLbl: UILabel?
    @IBOutlet weak var addTour: UIButton?
    var visitsForDate: [VisitModel] = []
    var date: String = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        tablview?.delegate = self
        tablview?.dataSource = self
        nameLbl?.text = date
        addTour?.cornerRadius = 8
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func addTourAction() {
//        guard !selectedDate.isEmpty else {
//            print("Selected date is empty")
//            return
//        }
//
//        let storyboard = UIStoryboard(name: "Visits", bundle: .main)
//        if let detailVC = storyboard.instantiateViewController(withIdentifier: "CreateVisitsPlanVC") as? CreateVisitsPlanVC {
//            detailVC.selectedDate = selectedDate
//            detailVC.visitId = visitId // if it's not set, pass "" or EMPTY
//            self.navigationController?.pushViewController(detailVC, animated: true)
//        }
    }
}

extension AllVisitsListVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return visitsForDate.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "AllVisitsCell", for: indexPath) as? AllVisitsCell else {
            return UITableViewCell()
        }
        let visit = visitsForDate[indexPath.row]
        cell.nameLabl?.text = "Name: \(visit.name ?? EMPTY)"
        cell.workingWithLabl?.text = "Working With: \(visit.participant?.name ?? EMPTY)"
        cell.typeLbl?.text = visit.account?.type
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
       
    }
}

class AllVisitsCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var workingWithLabl: UILabel?
    @IBOutlet var typeLbl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}

