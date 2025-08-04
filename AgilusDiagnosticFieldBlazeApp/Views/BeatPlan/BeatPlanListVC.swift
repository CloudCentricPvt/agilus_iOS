//
//  BeatPlanListVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class BeatPlanListVC: UIViewController {
    @IBOutlet var tablview: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var backBtn: UIButton?
    var dateFormatter = CustomDateFormatter()
    var beatPlan: [BeatPlan]?
    var customer = Doctor(dict: [:])
    var isFromHomeScreen: Bool = false
    var customDateFormatter = CustomDateFormatter()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestureToDismissKeyboard()
        floatingButton?.layer.cornerRadius = 25
        tablview?.rowHeight = UITableView.automaticDimension
        tablview?.estimatedRowHeight = 60
        if isFromHomeScreen {
            backBtn?.isHidden = false
        } else {
            backBtn?.isHidden = true
        }
    }
    
    override func viewWillAppear(_ animated: Bool) {
        Utility.getAllBeatPlan { success in
            if success {
                self.beatPlan = GlobalData.allBeatPlan
                if self.beatPlan?.count ?? 0 > 0 {
                    DispatchQueue.main.async {
                        self.tablview?.reloadData()
                        self.noDataFoundVw?.isHidden = true
                    }
                } else {
                    DispatchQueue.main.async {
                        self.noDataFoundVw?.isHidden = false
                        self.tablview?.isHidden = true
                    }
                }
            }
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
    
    @IBAction func addIconaAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "BeatPlan", bundle: storyboardBundle)
        let createBeatPlanVC = storyboard.instantiateViewController(withIdentifier: "CreateBeatPlanVC") as! CreateBeatPlanVC
        
        self.navigationController?.pushViewController(createBeatPlanVC, animated: true)
    }
}
extension BeatPlanListVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return beatPlan?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "BeatPlanListVCCell", for: indexPath) as? BeatPlanListVCCell else {
            return UITableViewCell()
        }
        let beatPlanDict = beatPlan?[indexPath.row]
        cell.nameLabl?.text = (beatPlanDict?.name?.isEmpty ?? false) ? "N/A" : beatPlanDict?.name
        cell.ownerNameLabl?.text = beatPlanDict?.owner?.name
        cell.dateLbl?.text = customDateFormatter.formatDateForTasks(beatPlanDict?.createdDate ?? EMPTY)
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 90
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let beatPlanDict = beatPlan?[indexPath.row]
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
        let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as! DetailVC
        detailVC.beatPlan = beatPlanDict
        detailVC.isBeatPlan = true
        self.navigationController?.pushViewController(detailVC, animated: true)
    }
}

class BeatPlanListVCCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var ownerNameLabl: UILabel?
    @IBOutlet var dateLbl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
