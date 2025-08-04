//
//  ProductListVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 01/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class ProductListVC: UIViewController {
    @IBOutlet var tableView: UITableView?
    @IBOutlet var noDataFoundVw: UIView?
    var productList = [ProductByPriceBook]()
    var priceId: String = ""
    var selectedLineItems: [OrderLineItem] = []
    var onItemsSaved: (([OrderLineItem]) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getAllPassbook(pricebookId: priceId) { success in
            if success {
                if GlobalData.allPassbookProduct.count < 1 {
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
    
    func getAllPassbook(pricebookId: String, outerClosure: @escaping ((Bool) -> ())) -> () {
        let passbookService = PassbookService()
        passbookService.getAllProductsByPriceBookId(priceBookId: pricebookId, outerClosure: { error, response, status in
            if status == .success {
                GlobalData.allPassbookProduct.removeAll()
                let dict = response ?? [:]
                let customerDictArray = dict["records"] as? [[String : Any]] ?? []
                for customerDict in customerDictArray {
                    GlobalData.allPassbookProduct.append(ProductByPriceBook(dict: customerDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    @IBAction func backAction() {
        onItemsSaved?(selectedLineItems)
        self.navigationController?.popViewController(animated: true)
    }
}

extension ProductListVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return GlobalData.allPassbookProduct.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: ProductListCell = tableView.dequeueReusableCell(withIdentifier: "ProductListCell", for: indexPath) as! ProductListCell
        let productDict = GlobalData.allPassbookProduct[indexPath.row]
        cell.nameLabl?.text = productDict.product?.name
        cell.priceLbl?.text = productDict.cuListPrice
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 80
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let productDict = GlobalData.allPassbookProduct[indexPath.row]
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
        let orderLineItemVC = storyboard.instantiateViewController(withIdentifier: "OrderLineItemVC") as! OrderLineItemVC
        orderLineItemVC.productData = productDict
        orderLineItemVC.existingItems = selectedLineItems
        orderLineItemVC.onSave = { [weak self] newItem in
            self?.selectedLineItems.append(newItem)
        }
        self.navigationController?.pushViewController(orderLineItemVC, animated: true)
    }
}

class ProductListCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var nameLabl: UILabel?
    @IBOutlet var priceLbl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}

