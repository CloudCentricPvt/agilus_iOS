//
//  VisitPlanListVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 28/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class VisitPlanListVC: UIViewController {
    @IBOutlet var tablview: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var backBtn: UIButton?
    var dateFormatter = CustomDateFormatter()
    var tourPlan: [TourPlan]?
    var filteredRecord: [TourPlan] = []
    var customer = Doctor(dict: [:])
    var currentSearchText: String = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestureToDismissKeyboard()
        floatingButton?.layer.cornerRadius = 25
        Utility.getAllTodaysVisits { success in
        }
        Utility.getAllTourPlans { success in
            if success {
                self.tourPlan = GlobalData.allTourPlan 
                self.filteredRecord = GlobalData.allTourPlan
                if self.filteredRecord.count > 0 {
                    DispatchQueue.main.async {
                        self.tablview?.reloadData()
                        self.tablview?.isHidden = false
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
        let storyboard = UIStoryboard(name: "Visits", bundle: storyboardBundle)
        let createBeatPlanVC = storyboard.instantiateViewController(withIdentifier: "CreateTourPlanVC") as! CreateTourPlanVC
        self.navigationController?.pushViewController(createBeatPlanVC, animated: true)
        
//        let storyboardBundle = Bundle.main
//        let storyboard = UIStoryboard(name: "Visits", bundle: storyboardBundle)
//        let createBeatPlanVC = storyboard.instantiateViewController(withIdentifier: "CreateVisitsPlanVC") as! CreateVisitsPlanVC
//        self.navigationController?.pushViewController(createBeatPlanVC, animated: true)
    }


}
extension VisitPlanListVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return filteredRecord.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "VisitPlanCell", for: indexPath) as? VisitPlanCell else {
            return UITableViewCell()
        }
        let tourPlanDict = filteredRecord[indexPath.row]
        cell.nameLabl?.text = tourPlanDict.name
        cell.startdateLabl?.text = "Start Date: \(tourPlanDict.startDate ?? EMPTY)"
        cell.enddateLabl?.text = "End Date: \(tourPlanDict.endDate ?? EMPTY)"
        let status = tourPlanDict.approvalStatus
        if status == "Pending" {
            cell.typeLbl?.text = "Pending"
            cell.typeLbl?.textColor = .orange
        } else if status == "Approved" {
            cell.typeLbl?.text = "Approved"
            cell.typeLbl?.textColor = .green
        } else {
            cell.typeLbl?.text = "Draft"
            cell.typeLbl?.textColor = .gray
        }
        cell.configure(with: UIImage(named: "TableviewCellBackground"))
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let visitDict = filteredRecord[indexPath.row]
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Visits", bundle: storyboardBundle)
        let detailVC = storyboard.instantiateViewController(withIdentifier: "VisitDetailsCalenderListVw") as! VisitDetailsCalenderListVw
        detailVC.visitId = visitDict.id ?? EMPTY
        detailVC.name = visitDict.name ?? EMPTY
        self.navigationController?.pushViewController(detailVC, animated: true)
    }
}

class VisitPlanCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var startdateLabl: UILabel?
    @IBOutlet var enddateLabl: UILabel?
    @IBOutlet var typeLbl: UILabel?
    @IBOutlet var imgView: UIImageView?
    @IBOutlet var imageHeightConstraint: NSLayoutConstraint?
    private let bgImageView = UIImageView()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
        setupBackgroundImage()
        setupStyle()
    }
    
    private func setupBackgroundImage() {
        vw?.insertSubview(bgImageView, at: 0)
        bgImageView.translatesAutoresizingMaskIntoConstraints = false
        bgImageView.contentMode = .scaleToFill
        bgImageView.clipsToBounds = true
        
        bgImageView.setContentHuggingPriority(.defaultLow, for: .vertical)
        bgImageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)
        guard let vw = vw else { return }
        NSLayoutConstraint.activate([
            bgImageView.topAnchor.constraint(equalTo: vw.topAnchor),
            bgImageView.bottomAnchor.constraint(equalTo: vw.bottomAnchor),
            bgImageView.leadingAnchor.constraint(equalTo: vw.leadingAnchor),
            bgImageView.trailingAnchor.constraint(equalTo: vw.trailingAnchor)
        ])
    }
    
    private func setupStyle() {
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor.lightGray.cgColor
        vw?.layer.masksToBounds = true
    }
    
    func configure(with image: UIImage?) {
        bgImageView.image = image
    }
}

extension VisitPlanListVC: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
            currentSearchText = searchText
            applyCombinedFilters()
        }

        func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
            searchBar.resignFirstResponder()
        }
    
    func applyCombinedFilters() {
        var baseList = tourPlan
        if !currentSearchText.isEmpty {
            let lowercasedSearch = currentSearchText.lowercased()
            
            baseList = baseList?.filter {
                ($0.name?.lowercased().contains(lowercasedSearch) ?? false) ||
                ($0.startDate?.lowercased().contains(lowercasedSearch) ?? false) ||
                ($0.endDate?.lowercased().contains(lowercasedSearch) ?? false)
            }
        }
        
        filteredRecord = baseList ?? []
        tablview?.reloadData()
        noDataFoundVw?.isHidden = !filteredRecord.isEmpty
        tablview?.isHidden = filteredRecord.isEmpty
    }
}






