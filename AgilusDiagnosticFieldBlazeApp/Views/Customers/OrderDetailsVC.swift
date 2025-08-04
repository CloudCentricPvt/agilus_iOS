//
//  OrderDetailsVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 16/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class OrderDetailsVC: UIViewController {
    @IBOutlet var salesOrderNumberLbl: UILabel?
    @IBOutlet var customerNameLbl: UILabel?
    @IBOutlet var orderDateLbl: UILabel?
    @IBOutlet var deliveryDateLbl: UILabel?
    @IBOutlet var priceBookLbl: UILabel?
    @IBOutlet var salesPersonLbl: UILabel?
    
    @IBOutlet var billingInfoMainVw: UIView?
    @IBOutlet var billingAddressVw: UIView?
    @IBOutlet var billingAddressBtn: UIButton?
    @IBOutlet var billingStreetLbl: UILabel?
    @IBOutlet var billingCityLbl: UILabel?
    @IBOutlet var billingZipLbl: UILabel?
    @IBOutlet var billingStateLbl: UILabel?
    @IBOutlet var billingCountryCLbl: UILabel?
    @IBOutlet var billingViewHeight: NSLayoutConstraint?
    
    @IBOutlet var shippingInfoMainVw: UIView?
    @IBOutlet var shippingAddressVw: UIView?
    @IBOutlet var shippingAddressBtn: UIButton?
    @IBOutlet var shippingStreetLbl: UILabel?
    @IBOutlet var shippingCityLbl: UILabel?
    @IBOutlet var shippingZipLbl: UILabel?
    @IBOutlet var shippingStateLbl: UILabel?
    @IBOutlet var shippingCountryCLbl: UILabel?
    @IBOutlet var shippingViewHeight: NSLayoutConstraint?
    
    @IBOutlet var orderLineInfoMainVw: UIView?
    @IBOutlet var orderLineItemVw: UIView?
    @IBOutlet var orderLineItemBtn: UIButton?
    @IBOutlet var orderLineItemTableView: UITableView?
    @IBOutlet var amountAfterDiscountLbl: UILabel?
    @IBOutlet var amountWithGSTLbl: UILabel?
    @IBOutlet var totalAmountLbl: UILabel?
    @IBOutlet var orderLineViewHeight: NSLayoutConstraint?
    @IBOutlet weak var tableViewHeightConstraint: NSLayoutConstraint?
    var isBillingDetailViewOpen: Bool = false
    var isShippingDetailViewOpen: Bool = false
    var isOrderLineItemViewOpen: Bool = false
    var priceBookName: String = ""
    var priceBook = [Passbook]()
    var customer = Doctor(dict: [:])
    var productList = [ProductByPriceBook]()
    var order: Order?
    
    var isBillingAddress: Bool = false {
        didSet {
            if isBillingAddress {
//                billingAddressButton?.backgroundColor = .darkGray
//                billingAddBtn?.image = UIImage(named: "up")
                isBillingDetailViewOpen = true
                billingViewHeight?.constant = 320
                billingAddressVw?.isHidden = false
//                billingAddressView?.isHidden = false
//                billingAddressView?.borderWidth = 1
//                billingAddressView?.borderColor = UIColor(red: 64/255.0,
//                                                          green: 197/255.0,
//                                                          blue: 154/255.0,
//                                                          alpha: 1.0)
            } else {
//                billingAddressButton?.backgroundColor = UIColor(red: 64/255.0,
//                                                                green: 197/255.0,
//                                                                blue: 154/255.0,
//                                                                alpha: 1.0)
                isBillingDetailViewOpen = false
                billingViewHeight?.constant = 0
                billingAddressVw?.isHidden = true
//                billingAddressView?.isHidden = true
//                billingAddBtn?.image = UIImage(named: "dropdown")

            }
        }
    }
    
    var isShippingAddress: Bool = false {
        didSet {
            if isShippingAddress {
//                shippingAddressBtn?.backgroundColor = .darkGray
//                shippingAddBtn?.image = UIImage(named: "up")
                shippingAddressVw?.isHidden = false
                isShippingDetailViewOpen = true
                shippingViewHeight?.constant = 320
//                shippingAddressView?.isHidden = false
//                shippingAddressView?.borderWidth = 1
//                shippingAddressView?.borderColor = UIColor(red: 64/255.0,
//                                                           green: 197/255.0,
//                                                           blue: 154/255.0,
//                                                           alpha: 1.0)
            } else {
//                shippingAddressBtn?.backgroundColor = UIColor(red: 64/255.0,
//                                                              green: 197/255.0,
//                                                              blue: 154/255.0,
//                                                              alpha: 1.0)
                shippingAddressVw?.isHidden = true
                isShippingDetailViewOpen = false
                shippingViewHeight?.constant = 0
//                shippingAddressView?.isHidden = true
//                shippingAddBtn?.image = UIImage(named: "dropdown")
            }
        }
    }
    
    var isOrderLine: Bool = false {
        didSet {
            if isOrderLine {
//                shippingAddressBtn?.backgroundColor = .darkGray
//                shippingAddBtn?.image = UIImage(named: "up")
                isOrderLineItemViewOpen = true
                orderLineViewHeight?.constant = 300
                orderLineItemVw?.isHidden = false
//                shippingAddressView?.isHidden = false
//                shippingAddressView?.borderWidth = 1
//                shippingAddressView?.borderColor = UIColor(red: 64/255.0,
//                                                           green: 197/255.0,
//                                                           blue: 154/255.0,
//                                                           alpha: 1.0)
            } else {
//                shippingAddressBtn?.backgroundColor = UIColor(red: 64/255.0,
//                                                              green: 197/255.0,
//                                                              blue: 154/255.0,
//                                                              alpha: 1.0)
                isOrderLineItemViewOpen = false
                orderLineItemVw?.isHidden = true
                orderLineViewHeight?.constant = 0
//                shippingAddressView?.isHidden = true
//                shippingAddBtn?.image = UIImage(named: "dropdown")
            }
        }
    }


    override func viewDidLoad() {
        super.viewDidLoad()
        orderLineItemTableView?.rowHeight = UITableView.automaticDimension
        orderLineItemTableView?.estimatedRowHeight = 200
        tableViewHeightConstraint?.constant = 200
        self.updateTableView()
        shippingViewHeight?.constant = 0
        shippingAddressVw?.isHidden = true
        billingAddressVw?.isHidden = true
        billingViewHeight?.constant = 0
        orderLineItemVw?.isHidden = true
        orderLineViewHeight?.constant = 0
        shippingInfoMainVw?.dropShadow()
        billingInfoMainVw?.dropShadow()
        orderLineInfoMainVw?.dropShadow()
        setUpUI()
    }
    
    func updateTableView() {
        orderLineItemTableView?.reloadData()

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            self.orderLineItemTableView?.layoutIfNeeded()
            let height = self.orderLineItemTableView?.contentSize.height ?? 0
            self.tableViewHeightConstraint?.constant = height
            self.view.layoutIfNeeded()
        }
    }
    
    
    func setUpUI() {
        salesOrderNumberLbl?.text = order?.name
        customerNameLbl?.text = order?.reAccount?.name
        orderDateLbl?.text = order?.daOrderDate
        deliveryDateLbl?.text = order?.daOrderDate
        salesPersonLbl?.text = order?.salesPerson?.name
        billingStreetLbl?.text = order?.billingStreet
        billingCityLbl?.text = order?.billingCity
        billingZipLbl?.text = order?.billingPostalCode
        billingStateLbl?.text = order?.billingState
        billingCountryCLbl?.text = order?.billingCountry
        shippingStreetLbl?.text = order?.shippingStreet
        shippingCityLbl?.text = order?.shippingCity
        shippingZipLbl?.text = order?.shippingPostalCode
        shippingStateLbl?.text = order?.shippingState
        shippingCountryCLbl?.text = order?.shippingCountry
        let totalAmountAfterDis = Double(order?.totalAmountAfterDiscount ?? 0.0)
        amountAfterDiscountLbl?.text = "₹\(totalAmountAfterDis)"
        let totalAmountWIthGST = Double(order?.totalAmountWithGST ?? 0.0)
        amountWithGSTLbl?.text = "₹\(totalAmountWIthGST)"
        let totalAmountt = Double(order?.totalAmount ?? 0.0)
        totalAmountLbl?.text = "₹\(totalAmountt)"
        priceBookLbl?.text = order?.rePriceBookName
        orderLineItemTableView?.reloadData()
    }
    
    @IBAction func billingButtonAction(_ sender: Any) {
        isBillingAddress = !isBillingAddress
    }
    
    @IBAction func shippingButtonAction(_ sender: Any) {
        isShippingAddress = !isShippingAddress
    }
    
    @IBAction func orderLineButtonAction() {
        isOrderLine = !isOrderLine
    }

    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
}

class OrderLineCell: UITableViewCell {
    @IBOutlet var headingLbl: UILabel?
    @IBOutlet var salesPriceLbl: UILabel?
    @IBOutlet var quantityLbl: UILabel?
    @IBOutlet var finalAmountLbl: UILabel?
    @IBOutlet var amountWithDiscountLbl: UILabel?
    @IBOutlet var amountWithGSTLbl: UILabel?
    @IBOutlet var availableSchemeLbl: UILabel?
    @IBOutlet var vw: UIView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 10.0
        vw?.layer.masksToBounds = true
        if let vw = vw {
            vw.borderWidth = 1
            vw.borderColor = .blue
            vw.layer.shadowColor = UIColor.black.cgColor
            vw.layer.shadowOpacity = 0.3
            vw.layer.shadowOffset = CGSize(width: 0, height: 4)
            vw.layer.shadowRadius = 4
            let shadowRect = CGRect(x: 0, y: vw.bounds.height - 4, width: vw.bounds.width, height: 4)
            vw.layer.shadowPath = UIBezierPath(rect: shadowRect).cgPath
        }
    }
}

extension OrderDetailsVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return order?.lineItems.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = orderLineItemTableView?.dequeueReusableCell(withIdentifier: "OrderLineCell", for: indexPath) as! OrderLineCell
        let orderDict = order?.lineItems[indexPath.row]
//        let productName = GlobalData.allPassbookProduct.first(where: { $0.priceBook?.id == self.customer.re_Price_Book__c })?.product?.name ?? ""
//        cell.headingLbl?.text = productName
        cell.salesPriceLbl?.text = "\(Double(orderDict?.cuSalesPrice ?? 0.0))"
        cell.quantityLbl?.text = "\(Int(orderDict?.nuQuantity ?? 0))"
        cell.finalAmountLbl?.text = "\(Double(orderDict?.cuAmount ?? 0.0))"
        cell.amountWithDiscountLbl?.text = "\(Double(orderDict?.cuAmountAfterDiscount ?? 0.0))"
        cell.amountWithGSTLbl?.text = "\(Double(orderDict?.cuAmountWithGST ?? 0.0))"
        cell.availableSchemeLbl?.text = orderDict?.schemeCode == nil ? "" : orderDict?.schemeCode
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 200
    }

}
