//
//  StockListVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 26/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class StockListVC: UIViewController {
    @IBOutlet var tablview: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var backBtn: UIButton?
    var dateFormatter = CustomDateFormatter()
    var stock: [Stock]?
    var customer = Doctor(dict: [:])
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addTapGestureToDismissKeyboard()
        floatingButton?.layer.cornerRadius = 25
        tablview?.rowHeight = UITableView.automaticDimension
        tablview?.estimatedRowHeight = 60
        Utility.getAllStocks { success in
            if success {
                self.stock = GlobalData.allStock
                if self.stock?.count ?? 0 > 0 {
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
        let storyboard = UIStoryboard(name: "Stock", bundle: storyboardBundle)
        let createBeatPlanVC = storyboard.instantiateViewController(withIdentifier: "CreateStockVC") as! CreateStockVC
        self.navigationController?.pushViewController(createBeatPlanVC, animated: true)
    }
}

extension StockListVC: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return stock?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "StockListCell", for: indexPath) as? StockListCell else {
            return UITableViewCell()
        }
        let stockDict = stock?[indexPath.row]
        cell.nameLabl?.text = (stockDict?.name?.isEmpty ?? false) ? "N/A" : stockDict?.name
        cell.dateLbl?.text = stockDict?.date
        cell.subHeadingLabl?.text = stockDict?.account?.name
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let stockDict = stock?[indexPath.row]
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
        let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as! DetailVC
        detailVC.stock = stockDict
        detailVC.isStock = true
        detailVC.customer = customer
        self.navigationController?.pushViewController(detailVC, animated: true)
    }
}

class StockListCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var dateLbl: UILabel?
    @IBOutlet var subHeadingLabl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
