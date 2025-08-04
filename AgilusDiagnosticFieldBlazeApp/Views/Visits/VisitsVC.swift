//
//  VisitsVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 10/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class VisitsVC: UIViewController {
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet weak var startButton: UIButton?
    @IBOutlet weak var dailyRecordTable: UITableView?
    @IBOutlet weak var allBtn: UIButton?
    @IBOutlet weak var pendingBtn: UIButton?
    @IBOutlet weak var completedBtn: UIButton?
    @IBOutlet weak var cancelledBtn: UIButton?
    var isDailyRecordOpen = false
    var todaysVisit = [TodaysVisit]()
    var filteredRecord: [TodaysVisit] = []
    var totalCompleteVisit = 0
    var totalPendingVisit = 0
    let todaysVisitsTable = TodaysVisitsTable()
    var isAllEnable: Bool = false
    var isCompletedEnable: Bool = false
    var isPendingEnable: Bool = false
    var isCancelledEnable: Bool = false
    var todaysVisitDict: TodaysVisit?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        dailyRecordTable?.rowHeight = UITableView.automaticDimension
        dailyRecordTable?.estimatedRowHeight = 130
    }
    
    override func viewWillAppear(_ animated: Bool) {
        setUpInitialUI()
    }
    
    func setUpInitialUI() {
        filteredRecord = todaysVisitsTable.getTodaysVisits()
        DispatchQueue.main.async {
            if self.filteredRecord.count < 1 {
                self.noDataFoundVw?.isHidden = false
                self.dailyRecordTable?.isHidden = true
            } else {
                self.noDataFoundVw?.isHidden = true
                self.dailyRecordTable?.isHidden = false
                self.dailyRecordTable?.reloadData()
            }
        }
        
        allBtn?.cornerRadius = 15
        pendingBtn?.cornerRadius = 15
        cancelledBtn?.cornerRadius = 15
        completedBtn?.cornerRadius = 15
        allBtn?.backgroundColor = .clear
        pendingBtn?.backgroundColor = .clear
        cancelledBtn?.backgroundColor = .clear
        completedBtn?.backgroundColor = .clear
        isAllEnable = false
        isPendingEnable = false
        isCancelledEnable = false
        isCompletedEnable = false
        filteredRecord = todaysVisitsTable.getTodaysVisits()
        DispatchQueue.main.async {
            if self.filteredRecord.count < 1 {
                self.noDataFoundVw?.isHidden = false
                self.dailyRecordTable?.isHidden = true
            } else {
                self.noDataFoundVw?.isHidden = true
                self.dailyRecordTable?.isHidden = false
                self.dailyRecordTable?.reloadData()
            }
        }
        //        allBtn?.setTitle("All(\(filteredRecord.count))", for: .normal)
        isAllEnable = true
        allBtn?.backgroundColor = UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0)
        allBtn?.setTitleColor(.white, for: .normal)
        pendingBtn?.borderWidth = 1
        pendingBtn?.borderColor = UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0)
        pendingBtn?.setTitleColor(UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0), for: .normal)
        completedBtn?.borderWidth = 1
        completedBtn?.borderColor = UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0)
        completedBtn?.setTitleColor(UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0), for: .normal)
        cancelledBtn?.borderWidth = 1
        cancelledBtn?.borderColor = UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0)
        cancelledBtn?.setTitleColor(UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0), for: .normal)
    }
    
    @IBAction func topActionAction( _ sender: UIButton) {
        allBtn?.cornerRadius = 15
        pendingBtn?.cornerRadius = 15
        cancelledBtn?.cornerRadius = 15
        completedBtn?.cornerRadius = 15
        allBtn?.backgroundColor = .clear
        pendingBtn?.backgroundColor = .clear
        cancelledBtn?.backgroundColor = .clear
        completedBtn?.backgroundColor = .clear
        isAllEnable = false
        isPendingEnable = false
        isCancelledEnable = false
        isCompletedEnable = false
        if sender.tag == 101 {
            filteredRecord = todaysVisitsTable.getTodaysVisits()
            DispatchQueue.main.async {
                if self.filteredRecord.count < 1 {
                    self.noDataFoundVw?.isHidden = false
                    self.dailyRecordTable?.isHidden = true
                } else {
                    self.noDataFoundVw?.isHidden = true
                    self.dailyRecordTable?.isHidden = false
                    self.dailyRecordTable?.reloadData()
                }
            }
            //            allBtn?.setTitle("All(\(filteredRecord.count))", for: .normal)
            isAllEnable = true
            allBtn?.backgroundColor = UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0)
            allBtn?.setTitleColor(.white, for: .normal)
            pendingBtn?.borderWidth = 1
            pendingBtn?.borderColor = UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0)
            pendingBtn?.setTitleColor(UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0), for: .normal)
            completedBtn?.borderWidth = 1
            completedBtn?.borderColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            completedBtn?.setTitleColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .normal)
            cancelledBtn?.borderWidth = 1
            cancelledBtn?.borderColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            cancelledBtn?.setTitleColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .normal)
            
        } else if sender.tag == 102  {
            DispatchQueue.main.async {
                self.filteredRecord = self.todaysVisitsTable.getTodaysVisits().filter({ $0.status == "Planned" ||  $0.status == "Rescheduled" })
                DispatchQueue.main.async {
                    if self.filteredRecord.count < 1 {
                        self.noDataFoundVw?.isHidden = false
                        self.dailyRecordTable?.isHidden = true
                    } else {
                        self.noDataFoundVw?.isHidden = true
                        self.dailyRecordTable?.isHidden = false
                        self.dailyRecordTable?.reloadData()
                    }
                }
            }
            //            pendingBtn?.setTitle("Pending(\(filteredRecord.count))", for: .normal)
            isPendingEnable = true
            pendingBtn?.backgroundColor = UIColor(red: 64/255.0,
                                                  green: 197/255.0,
                                                  blue: 154/255.0,
                                                  alpha: 1.0)
            pendingBtn?.setTitleColor(.white, for: .normal)
            allBtn?.borderWidth = 1
            allBtn?.borderColor = UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0)
            allBtn?.setTitleColor(UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0), for: .normal)
            completedBtn?.borderWidth = 1
            completedBtn?.borderColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            completedBtn?.setTitleColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .normal)
            cancelledBtn?.borderWidth = 1
            cancelledBtn?.borderColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            cancelledBtn?.setTitleColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .normal)
        } else if sender.tag == 103  {
            DispatchQueue.main.async {
                self.filteredRecord = self.todaysVisitsTable.getTodaysVisits().filter({ $0.status == "Completed" })
                DispatchQueue.main.async {
                    if self.filteredRecord.count < 1 {
                        self.noDataFoundVw?.isHidden = false
                        self.dailyRecordTable?.isHidden = true
                    } else {
                        self.noDataFoundVw?.isHidden = true
                        self.dailyRecordTable?.isHidden = false
                        self.dailyRecordTable?.reloadData()
                    }
                }
            }
            //            completedBtn?.setTitle("Completed(\(filteredRecord.count))", for: .normal)
            isCompletedEnable = true
            completedBtn?.backgroundColor = UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0)
            completedBtn?.setTitleColor(.white, for: .normal)
            allBtn?.borderWidth = 1
            allBtn?.borderColor = UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0)
            allBtn?.setTitleColor(UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0), for: .normal)
            pendingBtn?.borderWidth = 1
            pendingBtn?.borderColor = UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0)
            pendingBtn?.setTitleColor(UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0), for: .normal)
            cancelledBtn?.borderWidth = 1
            cancelledBtn?.borderColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            cancelledBtn?.setTitleColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .normal)
        } else if sender.tag == 104  {
            DispatchQueue.main.async {
                self.filteredRecord = self.todaysVisitsTable.getTodaysVisits().filter({ $0.status == "Cancelled" })
                DispatchQueue.main.async {
                    if self.filteredRecord.count < 1 {
                        self.noDataFoundVw?.isHidden = false
                        self.dailyRecordTable?.isHidden = true
                    } else {
                        self.noDataFoundVw?.isHidden = true
                        self.dailyRecordTable?.isHidden = false
                        self.dailyRecordTable?.reloadData()
                    }
                }
            }
            //            cancelledBtn?.setTitle("Cancelled(\(filteredRecord.count))", for: .normal)
            isCancelledEnable = true
            cancelledBtn?.backgroundColor = UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0)
            cancelledBtn?.setTitleColor(.white, for: .normal)
            allBtn?.borderWidth = 1
            allBtn?.borderColor = UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0)
            allBtn?.setTitleColor(UIColor(red: 64/255.0,
                                          green: 197/255.0,
                                          blue: 154/255.0,
                                          alpha: 1.0), for: .normal)
            pendingBtn?.borderWidth = 1
            pendingBtn?.borderColor = UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0)
            pendingBtn?.setTitleColor(UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0), for: .normal)
            completedBtn?.borderWidth = 1
            completedBtn?.borderColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            completedBtn?.setTitleColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .normal)
        }
    }
    
    func showAlert(message: String) {
        let alert = UIAlertController(title: "Alert", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension VisitsVC: UITableViewDelegate, UITableViewDataSource, CustomCellDelegate {
    func didTapButton(dict: TodaysVisit) {
        print(dict)
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredRecord.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = dailyRecordTable?.dequeueReusableCell(withIdentifier: "VisitsCell", for: indexPath) as! VisitsCell
        let todaysVisitDict = filteredRecord[indexPath.row]
        cell.nameLabel?.text = ((todaysVisitDict.account?.name?.isEmpty ?? false) || (todaysVisitDict.account?.name == nil)) ? "N/A" : todaysVisitDict.account?.name
        cell.emailLabel?.text = ((todaysVisitDict.account?.email?.isEmpty ?? false) || (todaysVisitDict.account?.email == nil)) ? "N/A" : todaysVisitDict.account?.email
        cell.typeLbl?.text = ((todaysVisitDict.account?.type?.isEmpty ?? false) || (todaysVisitDict.account?.type == nil)) ? "N/A" : todaysVisitDict.account?.type
        cell.phoneLabel?.text = ((todaysVisitDict.account?.mobileNumber?.isEmpty ?? false) || (todaysVisitDict.account?.mobileNumber == nil)) ? "N/A" : todaysVisitDict.account?.mobileNumber
        if todaysVisitDict.status == "Completed" {
            cell.completedIcon?.isHidden = false
        }else{
            cell.completedIcon?.isHidden = true
        }
        cell.delegate = self
        cell.visitData = todaysVisitDict
        if (todaysVisitDict.checkedInLatitude != nil && todaysVisitDict.checkedOutLatitude == nil) {
            cell.statusLabel?.text = "InProgress"
        } else {
            cell.statusLabel?.text = todaysVisitDict.status
        }
        
        if todaysVisitDict.status == "Completed" {
            cell.statusLabel?.textColor = UIColor(red: 64/255.0,
                                                  green: 197/255.0,
                                                  blue: 154/255.0,
                                                  alpha: 1.0)
        } else if todaysVisitDict.status == "Cancelled" {
            cell.statusLabel?.textColor = .red
        } else {
            cell.statusLabel?.textColor = .orange
        }
        cell.mainView?.layer.cornerRadius = 10
        cell.mainView?.layer.borderWidth = 1
        cell.mainView?.layer.borderColor = UIColor.lightGray.cgColor
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let dict = filteredRecord[indexPath.row]
        if dict.status == "Completed" {
            showAlert(message: "You can't open this visit because it is marked as 'Completed'")
            return
        } else if dict.status == "Rescheduled" {
            showAlert(message: "You can't open this visit because it is marked as 'Rescheduled'")
            return
        } else if dict.status == "Cancelled" {
            showAlert(message: "You can't open this visit because it is marked as 'Cancelled'")
            return
        } else {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Visits", bundle: storyboardBundle)
            let todaysVisitDetailVC = storyboard.instantiateViewController(withIdentifier: "TodaysVisitDetailVC") as! TodaysVisitDetailVC
            todaysVisitDetailVC.todaysVisitDict = dict
            self.navigationController?.pushViewController(todaysVisitDetailVC, animated: true)
        }
    }
    
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let dict = self.filteredRecord[indexPath.row]
        if dict.status != "Completed" && dict.status != "Cancelled" {
            let editAction = UIContextualAction(style: .normal, title: "Edit") { [weak self] (action, view, completionHandler) in
                guard let self = self else { return }
                let storyboard = UIStoryboard(name: "Visits", bundle: .main)
                if let updateTourPlanVC = storyboard.instantiateViewController(withIdentifier: "UpdateTourPlanVC") as? UpdateTourPlanVC {
                    updateTourPlanVC.isFromUpdate = true
                    updateTourPlanVC.todaysVisitDict = dict
                    updateTourPlanVC.completionaHandler = { refreshTableView in
                        self.filteredRecord = self.todaysVisitsTable.getTodaysVisits()
                        DispatchQueue.main.async {
                            self.dailyRecordTable?.reloadData()
                        }
                    }
                    self.navigationController?.pushViewController(updateTourPlanVC, animated: true)
                }
                completionHandler(true)
            }
            
            editAction.backgroundColor = UIColor.systemBlue
            return UISwipeActionsConfiguration(actions: [editAction])
        }
        
        return nil
    }
}

protocol CustomCellDelegate: AnyObject {
    func didTapButton(dict : TodaysVisit)
}

class VisitsCell: UITableViewCell {
    @IBOutlet weak var statusLabel: UILabel?
    @IBOutlet weak var completedIcon: UIButton?
    @IBOutlet weak var typeLbl: UILabel?
    @IBOutlet weak var emailLabel: UILabel?
    @IBOutlet weak var phoneLabel: UILabel?
    @IBOutlet weak var nameLabel: UILabel?
    @IBOutlet weak var directionBTn: UIButton?
    @IBOutlet weak var callBTn: UIButton?
    @IBOutlet weak var mainView: UIView?
    weak var delegate: CustomCellDelegate?
    var name:String = ""
    var visitData: TodaysVisit?

    
    override func awakeFromNib() {
        super.awakeFromNib()
    }
    
    @IBAction func statusButtonAction(_ sender: UIButton) {
        if let visit = visitData {
            delegate?.didTapButton(dict: visit)
        }
    }
}
