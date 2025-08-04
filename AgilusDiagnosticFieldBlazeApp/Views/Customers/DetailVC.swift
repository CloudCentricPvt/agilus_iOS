//
//  DetailVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 19/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import MapKit

class DetailVC: UIViewController {
    @IBOutlet var headerLbl: UILabel?
    @IBOutlet var beatPlanVw: UIView?
    @IBOutlet var beatPlanNameLbl: UILabel?
    @IBOutlet var beatPlanTypeLbl: UILabel?
    @IBOutlet var beatPlanDistributorLbl: UILabel?
    @IBOutlet var beatPlanTblVw: UITableView?
    @IBOutlet var beatPlanRelatedBtn: UIButton?
    @IBOutlet var beatPlanTblViewHeight: NSLayoutConstraint?
    
    @IBOutlet var visitsVw: UIView?
    @IBOutlet var visitsDetailsLbl: UILabel?
    @IBOutlet var visitsZoneLbl: UILabel?
    @IBOutlet var visitsCustomerNameLbl: UILabel?
    @IBOutlet var mapVw: MKMapView?
    @IBOutlet var visistVw1: UIView?
    @IBOutlet var visistVw2: UIView?
    @IBOutlet var visistVw3: UIView?
    
    @IBOutlet var stocksVw: UIView?
    @IBOutlet var stocksIdLbl: UILabel?
    @IBOutlet var stocksDateLbl: UILabel?
    @IBOutlet var stocksCustomerNameLbl: UILabel?
    @IBOutlet var stocksTblVw: UITableView?
    @IBOutlet var stocksTblViewHeight: NSLayoutConstraint?
    
    @IBOutlet var returnsVw: UIView?
    @IBOutlet var returnsNameLbl: UILabel?
    @IBOutlet var returnsDateLbl: UILabel?
    @IBOutlet var returnsCustomerNameLbl: UILabel?
    @IBOutlet var returnsTblVw: UITableView?
    @IBOutlet var returnsTblViewHeight: NSLayoutConstraint?
    
    
    var beatPlan: BeatPlan?
    var visit: Visits?
    var stock: Stock?
    var returns: Returns?
    var stockLineItems: StockLineItems?
    var returnsLineItems: ReturnsLineItems?
    var customer: Doctor?
    
    var isBeatPlan: Bool = false
    var isVisit: Bool = false
    var isStock: Bool = false
    var isReturns: Bool = false
    
    var isBeatPlanEnabled: Bool = false {
        didSet {
            if isBeatPlanEnabled {
                beatPlanTblVw?.isHidden = false
                updateTableViewHeight()
            } else {
                beatPlanTblViewHeight?.constant = 0
            }
        }
    }
    
    var isStockEnabled: Bool = false {
        didSet {
            if isStockEnabled {
                stocksTblViewHeight?.constant = 120
            } else {
                stocksTblViewHeight?.constant = 0
            }
        }
    }
    
    var isReturnsEnabled: Bool = false {
        didSet {
            if isReturnsEnabled {
                returnsTblViewHeight?.constant = 120
            } else {
                returnsTblViewHeight?.constant = 0
            }
        }
    }
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        beatPlanTblVw?.estimatedRowHeight = 60
        beatPlanTblVw?.rowHeight = UITableView.automaticDimension
    }
    
    func updateTableViewHeight() {
        let rowCount = beatPlan?.assignedCustomers.count
        let rowHeight: CGFloat = 60
        
        let totalHeight = CGFloat(rowCount ?? 0) * rowHeight
        beatPlanTblViewHeight?.constant = totalHeight
        beatPlanTblVw?.layoutIfNeeded()
    }
    
    func setupUI() {
        stocksTblViewHeight?.constant = 0
        returnsTblViewHeight?.constant = 0
        beatPlanTblViewHeight?.constant = 0
        visistVw1?.layer.cornerRadius = 8.0
        visistVw1?.layer.masksToBounds = true
        visistVw2?.layer.cornerRadius = 8.0
        visistVw2?.layer.masksToBounds = true
        visistVw3?.layer.cornerRadius = 8.0
        visistVw3?.layer.masksToBounds = true
        visitsVw?.borderWidth = 1
        visitsVw?.borderColor = .gray
        visitsVw?.layer.cornerRadius = 8.0
        visitsVw?.layer.masksToBounds = true
        beatPlanVw?.isHidden = true
        visitsVw?.isHidden = true
        stocksVw?.isHidden = true
        returnsVw?.isHidden = true
        if isBeatPlan {
            beatPlanVw?.isHidden = false
            setUpBeatPlanUI()
        } else if isVisit {
            visitsVw?.isHidden = false
            setUpVisitsUI()
        } else if isStock {
            stocksVw?.isHidden = false
            setUpStocksUI()
        } else if isReturns {
            returnsVw?.isHidden = false
            setUpReturnsUI()
        }
    }
    
    func setUpReturnsUI() {
        returnsNameLbl?.text = returns?.name
        returnsDateLbl?.text = returns?.date
        returnsCustomerNameLbl?.text = returns?.account?.name
    }
    
    func setUpStocksUI() {
        stocksIdLbl?.text = stock?.name
        stocksDateLbl?.text = stock?.date
        stocksCustomerNameLbl?.text = customer?.name
    }
    
    func setUpBeatPlanUI() {
        headerLbl?.text = "Beat Plan Detail"
        beatPlanNameLbl?.text = beatPlan?.name
        beatPlanTypeLbl?.text = beatPlan?.owner?.name
    }
    
    func setUpVisitsUI() {
        visitsDetailsLbl?.text = visit?.name
        visitsZoneLbl?.text = visit?.zoneRef?.name
        visitsCustomerNameLbl?.text = visit?.accountRef?.name
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func tableViewsActiosn(_ sender: UIButton) {
        switch sender.tag {
        case 1:
            isBeatPlanEnabled = !isBeatPlanEnabled
        case 2:
            isStockEnabled = !isStockEnabled
        case 3:
            isReturnsEnabled = !isReturnsEnabled
        default:
            return
        }
    }
}

extension DetailVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isBeatPlan {
            return beatPlan?.assignedCustomers.count ?? 0
        } else {
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if isBeatPlan {
            let cell: beatPlanDetailsCell = tableView.dequeueReusableCell(withIdentifier: "beatPlanDetailsCell", for: indexPath) as! beatPlanDetailsCell
            let assignedCustomersDict = beatPlan?.assignedCustomers[indexPath.row]
            cell.nameLabl?.text = assignedCustomersDict?.account?.name
            cell.typeLabl?.text = assignedCustomersDict?.account?.type
            return cell
        }
        return UITableViewCell()
    }
}

class beatPlanDetailsCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var typeLabl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
