//
//  DoctorListVC.swift
//  AgilusDiagnosticFieldBlazeApp
//
//  Created by Sakshi on 25/06/25.
//  Copyright © 2025 AgilusDiagnosticFieldBlazeAppOrganizationName. All rights reserved.
//

import UIKit

class DoctorListVC: UIViewController {
    @IBOutlet var tableView: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    @IBOutlet var allButton: UIButton?
    @IBOutlet var doctorButton: UIButton?
    @IBOutlet var ccButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var backBtn: UIButton?
    var isFromHomeScreen: Bool = false
    var doctor: [Doctor] = []
    var isAllEnable: Bool = false
    var isDoctorEnable: Bool = false
    var isCCEnable: Bool = false
    var filteredRecord: [Doctor] = []
    var currentSearchText: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        addTapGestureToDismissKeyboard()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        Utility.getAllDoctor { status in
            DispatchQueue.main.async {
                print(status)
                self.filteredRecord = GlobalData.allDoctor
                self.tableView?.reloadData()
                if self.filteredRecord.count < 1 {
                    self.noDataFoundVw?.isHidden = false
                    self.tableView?.isHidden = true
                } else {
                    self.noDataFoundVw?.isHidden = true
                    self.tableView?.isHidden = false
                    self.tableView?.reloadData()
                }
            }
        }
    }
    
    func setupUI() {
        allButton?.cornerRadius = 15
        doctorButton?.cornerRadius = 15
        ccButton?.cornerRadius = 15
        allButton?.backgroundColor = UIColor(red: 64/255.0,
                                             green: 197/255.0,
                                             blue: 154/255.0,
                                             alpha: 1.0)
        allButton?.setTitleColor(.white, for: .normal)
        doctorButton?.borderWidth = 1
        doctorButton?.borderColor = UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0)
        doctorButton?.setTitleColor(UIColor(red: 64/255.0,
                                         green: 197/255.0,
                                         blue: 154/255.0,
                                         alpha: 1.0), for: .normal)
        ccButton?.borderWidth = 1
        ccButton?.borderColor = UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0)
        ccButton?.setTitleColor(UIColor(red: 64/255.0,
                                         green: 197/255.0,
                                         blue: 154/255.0,
                                         alpha: 1.0), for: .normal)
        floatingButton?.layer.cornerRadius = 25
        searchVw?.delegate = self
        if isFromHomeScreen {
            backBtn?.isHidden = false
        } else {
            backBtn?.isHidden = true
        }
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
    
    @IBAction func topActionAction( _ sender: UIButton) {
        allButton?.cornerRadius = 15
        doctorButton?.cornerRadius = 15
        ccButton?.cornerRadius = 15
        allButton?.backgroundColor = .clear
        doctorButton?.backgroundColor = .clear
        ccButton?.backgroundColor = .clear
        isAllEnable = false
        isDoctorEnable = false
        isCCEnable = false
        if sender.tag == 101 {
            Utility.getAllDoctor { status in
                DispatchQueue.main.async {
                    print(status)
                    self.filteredRecord = GlobalData.allDoctor
                    if self.filteredRecord.count < 1 {
                        self.noDataFoundVw?.isHidden = false
                        self.tableView?.isHidden = true
                    } else {
                        self.noDataFoundVw?.isHidden = true
                        self.tableView?.isHidden = false
                        self.tableView?.reloadData()
                    }
                }
            }
            isAllEnable = true
            allButton?.backgroundColor = UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0)
            allButton?.setTitleColor(.white, for: .normal)
            doctorButton?.borderWidth = 1
            doctorButton?.borderColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            doctorButton?.setTitleColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .normal)
            ccButton?.borderWidth = 1
            ccButton?.borderColor = UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0)
            ccButton?.setTitleColor(UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0), for: .normal)
            
        } else if sender.tag == 102  {
            DispatchQueue.main.async {
                self.filteredRecord = GlobalData.allDoctor.filter({ $0.type__c == "Doctor" })
                if self.filteredRecord.count < 1 {
                    self.noDataFoundVw?.isHidden = false
                    self.tableView?.isHidden = true
                } else {
                    self.noDataFoundVw?.isHidden = true
                    self.tableView?.isHidden = false
                    self.tableView?.reloadData()
                }
            }
            isDoctorEnable = true
            doctorButton?.backgroundColor = UIColor(red: 64/255.0,
                                                    green: 197/255.0,
                                                    blue: 154/255.0,
                                                    alpha: 1.0)
            doctorButton?.setTitleColor(.white, for: .normal)
            ccButton?.borderColor = UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0)
            ccButton?.setTitleColor(UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0), for: .normal)
            allButton?.borderWidth = 1
            allButton?.borderColor = UIColor(red: 64/255.0,
                                             green: 197/255.0,
                                             blue: 154/255.0,
                                             alpha: 1.0)
            allButton?.setTitleColor(UIColor(red: 64/255.0,
                                             green: 197/255.0,
                                             blue: 154/255.0,
                                             alpha: 1.0), for: .normal)
            
        } else if sender.tag == 103  {
            isCCEnable = true
            DispatchQueue.main.async {
                self.filteredRecord = GlobalData.allDoctor.filter({ $0.type__c == "CC" })
                if self.filteredRecord.count < 1 {
                    self.noDataFoundVw?.isHidden = false
                    self.tableView?.isHidden = true
                } else {
                    self.noDataFoundVw?.isHidden = true
                    self.tableView?.isHidden = false
                    self.tableView?.reloadData()
                }
            }
            ccButton?.backgroundColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            ccButton?.setTitleColor(.white, for: .normal)
            doctorButton?.borderColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
            doctorButton?.setTitleColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .normal)
            allButton?.borderWidth = 1
            allButton?.borderColor = UIColor(red: 64/255.0,
                                             green: 197/255.0,
                                             blue: 154/255.0,
                                             alpha: 1.0)
            allButton?.setTitleColor(UIColor(red: 64/255.0,
                                             green: 197/255.0,
                                             blue: 154/255.0,
                                             alpha: 1.0), for: .normal)
            
        }
    }
    
    @IBAction func addIconaAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Doctor", bundle: storyboardBundle)
        let createDoctorVC = storyboard.instantiateViewController(withIdentifier: "CreateDoctorVC") as! CreateDoctorVC
        createDoctorVC.isForUpdate = false
        self.navigationController?.pushViewController(createDoctorVC, animated: true)
    }
}

extension DoctorListVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredRecord.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: DoctorCell = tableView.dequeueReusableCell(withIdentifier: "DoctorCell", for: indexPath) as! DoctorCell
        let doctorDict = filteredRecord[indexPath.row]
        cell.nameLabl?.text = doctorDict.name
        cell.accountOwnerLbl?.text = doctorDict.owner?.name
        cell.typeLabl?.text = (doctorDict.type__c?.isEmpty == false) ? doctorDict.type__c : "-"
        cell.specializationLbl?.text = doctorDict.piSpecilization__c?.isEmpty ?? false ? "-" : doctorDict.piSpecilization__c
        if doctorDict.latitude == nil || doctorDict.longitude == nil ||
            doctorDict.latitude == 0.0 || doctorDict.longitude == 0.0 {
            cell.locationBtn?.setImage(UIImage(named: "noLoaction"), for: .normal)
        } else {
            cell.locationBtn?.setImage(UIImage(named: "location"), for: .normal)
        }
        
        if doctorDict.phMobileNumber__c?.isEmpty ?? false ||  doctorDict.phMobileNumber__c == nil {
            cell.callBtn?.setImage(UIImage(named: "noCall"), for: .normal)
        } else {
            cell.callBtn?.setImage(UIImage(named: "call"), for: .normal)
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 181
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let dict = filteredRecord[indexPath.row]
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Doctor", bundle: storyboardBundle)
        let customerDetailsVC = storyboard.instantiateViewController(withIdentifier: "DoctorDetailVC") as! DoctorDetailVC
        customerDetailsVC.record = dict
        self.navigationController?.pushViewController(customerDetailsVC, animated: true)
    }
    
    func tableView(_ tableView: UITableView, leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let dict = self.filteredRecord[indexPath.row]
        let editAction = UIContextualAction(style: .normal, title: "Edit") { [weak self] (action, view, completionHandler) in
            guard let self = self else { return }
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Doctor", bundle: storyboardBundle)
            let customerDetailsVC = storyboard.instantiateViewController(withIdentifier: "CreateDoctorVC") as! CreateDoctorVC
            customerDetailsVC.isForUpdate = true
            customerDetailsVC.doctor = dict
            self.navigationController?.pushViewController(customerDetailsVC, animated: true)
            completionHandler(true)
        }
        
        editAction.backgroundColor = UIColor.systemBlue
        return UISwipeActionsConfiguration(actions: [editAction])
        
    }
}

class DoctorCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var accountOwnerLbl: UILabel?
    @IBOutlet var typeLabl: UILabel?
    @IBOutlet var specializationLbl: UILabel?
    @IBOutlet var callBtn: UIButton?
    @IBOutlet var locationBtn: UIButton?
    @IBOutlet var whatsappBtn: UIButton?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}

extension DoctorListVC: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            currentSearchText = searchText
            applyCombinedFilters()
        }

        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
        }
    
    func applyCombinedFilters() {
        var baseList = GlobalData.allDoctor

        if isDoctorEnable {
            baseList = baseList.filter { $0.type__c == "Doctor" }
        } else if isCCEnable {
            baseList = baseList.filter { $0.type__c == "CC" }
        }

        if !currentSearchText.isEmpty {
            let lowercasedSearch = currentSearchText.lowercased()

            baseList = baseList.filter {
                ($0.name?.lowercased().contains(lowercasedSearch) ?? false) ||
                ($0.type__c?.lowercased().contains(lowercasedSearch) ?? false) ||
                ($0.piVisitPlan?.lowercased().contains(lowercasedSearch) ?? false)
            }
        }

        filteredRecord = baseList
        tableView?.reloadData()
        noDataFoundVw?.isHidden = !filteredRecord.isEmpty
        tableView?.isHidden = filteredRecord.isEmpty
    }
}





