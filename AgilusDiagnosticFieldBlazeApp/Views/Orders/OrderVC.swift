//
//  OrderVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 20/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class OrderVC: UIViewController {
    @IBOutlet var tableVw: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    var isFromHomeScreen: Bool = false
    var order = [Order]()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        floatingButton?.layer.cornerRadius = 22.5
        tableVw?.rowHeight = UITableView.automaticDimension
        tableVw?.estimatedRowHeight = 120
        Utility.getAllDoctor { success in
            if success {
                DispatchQueue.main.async {
                    self.order = GlobalData.allOrders
                    self.tableVw?.reloadData()
                }
            }
        }
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func addIconaAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
        let createSalesOrderController = storyboard.instantiateViewController(withIdentifier: "CreateSalesOrderController") as! CreateSalesOrderController
        createSalesOrderController.isFromCustomer = false
        self.navigationController?.pushViewController(createSalesOrderController, animated: true)
    }
}

extension OrderVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return order.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: OrderCell = tableView.dequeueReusableCell(withIdentifier: "OrderCell", for: indexPath) as! OrderCell
        let orderDict = order[indexPath.row]
        cell.orderIdLbl?.text = orderDict.name
        cell.orderDateLbl?.text = orderDict.daOrderDate
        cell.customerNameLbl?.text = orderDict.reAccount?.name
        cell.salesPersonLbl?.text = orderDict.salesPerson?.name
        let totalPrice = orderDict.lineItems.reduce(0.0) { $0 + ($1.cuTotalPrice ?? 0.0) }
        cell.orderPriceLbl?.text = "₹\(String(format: "%.2f", totalPrice))"
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 130
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let orderDict = order[indexPath.row]
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
        let customerDetailsVC = storyboard.instantiateViewController(withIdentifier: "OrderDetailsVC") as! OrderDetailsVC
//        customerDetailsVC.customer = customer
        customerDetailsVC.order = orderDict
        self.navigationController?.pushViewController(customerDetailsVC, animated: true)
    }
}

class OrderCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var orderIdLbl: UILabel?
    @IBOutlet var orderDateLbl: UILabel?
    @IBOutlet var customerNameLbl: UILabel?
    @IBOutlet var salesPersonLbl: UILabel?
    @IBOutlet var orderPriceLbl: UILabel?
    @IBOutlet var orderStatusLbl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}
