//
//  CreateSalesOrderController.swift
//  FieldBlaze
//
//  Created by Sakshi on 15/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import DatePicker
import DropDown
import MaterialComponents.MaterialTextControls_OutlinedTextFields

class CreateSalesOrderController: UIViewController {
    @IBOutlet weak var searchCustomer: MDCOutlinedTextField?
    @IBOutlet weak var orderDate: MDCOutlinedTextField?
    @IBOutlet weak var deliveryDate: MDCOutlinedTextField?
    @IBOutlet weak var proceBook: MDCOutlinedTextField?
    @IBOutlet weak var schemeCode: MDCOutlinedTextField?
    @IBOutlet weak var addOrderLineButton: UIButton?
    @IBOutlet weak var applyBtn: UIButton?
    @IBOutlet weak var billingAddressButton: UIButton?
    @IBOutlet weak var priceBookButton: UIButton?
    @IBOutlet weak var subTotalLbl: UILabel?
    @IBOutlet weak var discountLbl: UILabel?
    @IBOutlet weak var amountAfterDiscountLbl: UILabel?
    @IBOutlet weak var withGSTLbl: UILabel?
    @IBOutlet weak var grandTotalLbl: UILabel?
    @IBOutlet weak var orderDateLabel: UILabel?
    @IBOutlet weak var deliveryDateLabel: UILabel?
    @IBOutlet weak var billingCity: MDCOutlinedTextField?
    @IBOutlet weak var billingState: MDCOutlinedTextField?
    @IBOutlet weak var billingCountry: MDCOutlinedTextField?
    @IBOutlet weak var billingStreet: MDCOutlinedTextField?
    @IBOutlet weak var billingPinCode: MDCOutlinedTextField?
    @IBOutlet weak var billingAddressView: UIView?
    @IBOutlet weak var shippingAddressBtn: UIButton?
    @IBOutlet weak var shippingCity: MDCOutlinedTextField?
    @IBOutlet weak var shippingState: MDCOutlinedTextField?
    @IBOutlet weak var shippingCountry: MDCOutlinedTextField?
    @IBOutlet weak var shippingStreet: MDCOutlinedTextField?
    @IBOutlet weak var shippingPinCode: MDCOutlinedTextField?
    @IBOutlet weak var shippingAddressView: UIView?
    @IBOutlet weak var remarksTxtView: UITextView?
    @IBOutlet weak var submitBtn: UIButton?
    @IBOutlet weak var productDetailsTable: UITableView?
    @IBOutlet weak var shippingAddressHeight: NSLayoutConstraint?
    @IBOutlet weak var billingAddressHeight: NSLayoutConstraint?
    @IBOutlet weak var selectStateView: UIView?
    @IBOutlet weak var tableViewHeightConstraint: NSLayoutConstraint?
    @IBOutlet weak var billingAddBtn: UIImageView?
    @IBOutlet weak var shippingAddBtn: UIImageView?
    @IBOutlet var countLbl: UILabel?
    var isBillingDetailViewOpen: Bool = false
    var isShippingDetailViewOpen: Bool = false
    let priceBookDropDown = DropDown()
    let customersDropDown = DropDown()
    let countryDropDown = DropDown()
    let stateDropDown = DropDown()
    let countryShippingDropDown = DropDown()
    let stateShippingDropDown = DropDown()
    var allTasks:[TodoTasks] = []
    var customer = Doctor(dict: [:])
    var customersArr: [Doctor] = []
    var passbook: [Passbook] = []
    var selectedPassbookId: String? = ""
    var selectedCustomersId: String? = ""
    var productList = [ProductByPriceBook]()
    var orderLineItems: [OrderLineItem] = []
    var orderDatePickerView = UIDatePicker()
    var deliveryDatePickerView = UIDatePicker()
    var activeTextField: UITextField?
    var customerService = DoctorService()
    var schemeDict = Scheme(dict: [:])
    var isFromCustomer: Bool = false
    
    var isBillingAddress: Bool = false {
        didSet {
            if isBillingAddress {
                billingAddressButton?.backgroundColor = .darkGray
                billingAddBtn?.image = UIImage(named: "up")
                isBillingDetailViewOpen = true
                billingAddressHeight?.constant = 320
                billingAddressView?.isHidden = false
                billingAddressView?.borderWidth = 1
                billingAddressView?.borderColor = UIColor(red: 64/255.0,
                                                          green: 197/255.0,
                                                          blue: 154/255.0,
                                                          alpha: 1.0)
            } else {
                billingAddressButton?.backgroundColor = UIColor(red: 64/255.0,
                                                                green: 197/255.0,
                                                                blue: 154/255.0,
                                                                alpha: 1.0)
                isBillingDetailViewOpen = false
                billingAddressHeight?.constant = 0
                billingAddressView?.isHidden = true
                billingAddBtn?.image = UIImage(named: "dropdown")

            }
        }
    }
    
    var isShippingAddress: Bool = false {
        didSet {
            if isShippingAddress {
                shippingAddressBtn?.backgroundColor = .darkGray
                shippingAddBtn?.image = UIImage(named: "up")
                isShippingDetailViewOpen = true
                shippingAddressHeight?.constant = 312
                shippingAddressView?.isHidden = false
                shippingAddressView?.borderWidth = 1
                shippingAddressView?.borderColor = UIColor(red: 64/255.0,
                                                           green: 197/255.0,
                                                           blue: 154/255.0,
                                                           alpha: 1.0)
            } else {
                shippingAddressBtn?.backgroundColor = UIColor(red: 64/255.0,
                                                              green: 197/255.0,
                                                              blue: 154/255.0,
                                                              alpha: 1.0)
                isShippingDetailViewOpen = false
                shippingAddressHeight?.constant = 0
                shippingAddressView?.isHidden = true
                shippingAddBtn?.image = UIImage(named: "dropdown")
            }
        }
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return false // Prevent typing
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        print(customer)
        orderDate?.delegate = self
        deliveryDate?.delegate = self
        Utility.getAllDoctor { status in
            self.customersArr = GlobalData.allDoctor
        }
        tableViewHeightConstraint?.constant = 300
        addTapGestureToDismissKeyboard()
        shippingAddressHeight?.constant = 0
        billingAddressView?.isHidden = true
        shippingAddressView?.isHidden = true
        billingAddressHeight?.constant = 0
        setupTextFields()
        Utility.getAllPassbook { success in
            if success {
                self.passbook = GlobalData.allPassbook
                print(self.passbook)
            }
        }
        productDetailsTable?.rowHeight = UITableView.automaticDimension
        productDetailsTable?.estimatedRowHeight = 200
        configureDatePicker(picker: orderDatePickerView, selector: #selector(orderDateDone))
        configureDatePicker(picker: deliveryDatePickerView, selector: #selector(deliveryDateDone))
        
        orderDate?.inputView = orderDatePickerView
        deliveryDate?.inputView = deliveryDatePickerView
        
        orderDate?.inputAccessoryView = toolbarWithDone(selector: #selector(orderDateDone))
        deliveryDate?.inputAccessoryView = toolbarWithDone(selector: #selector(deliveryDateDone))
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
    }
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    func setupTextFields() {
        billingAddressView?.dropShadow()
        shippingAddressView?.dropShadow()
        addOrderLineButton?.layer.cornerRadius = 24.0
        addOrderLineButton?.layer.masksToBounds = true
        applyBtn?.layer.cornerRadius = 8.0
        applyBtn?.layer.masksToBounds = true
        billingAddressButton?.layer.cornerRadius = 8.0
        billingAddressButton?.layer.masksToBounds = true
        shippingAddressBtn?.layer.cornerRadius = 8.0
        shippingAddressBtn?.layer.masksToBounds = true
        submitBtn?.layer.cornerRadius = 25.0
        submitBtn?.layer.masksToBounds = true
        remarksTxtView?.borderWidth = 1
        remarksTxtView?.borderColor = .lightGray
        remarksTxtView?.layer.cornerRadius = 8.0
        remarksTxtView?.layer.masksToBounds = true
        
        searchCustomer?.label.text = "Search Customer"
        searchCustomer?.setOutlineColor(.darkGray, for: .normal)
        searchCustomer?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        searchCustomer?.translatesAutoresizingMaskIntoConstraints = false
        searchCustomer?.text = customer.name
        searchCustomer?.delegate = self
        searchCustomer?.inputView = UIView()
        
        orderDate?.label.text = "Order Date*"
        orderDate?.setOutlineColor(.darkGray, for: .normal)
        orderDate?.setOutlineColor(UIColor(red: 64/255.0,
                                           green: 197/255.0,
                                           blue: 154/255.0,
                                           alpha: 1.0), for: .editing)
        orderDate?.translatesAutoresizingMaskIntoConstraints = false
        
        deliveryDate?.label.text = "Delivery Date*"
        deliveryDate?.setOutlineColor(.darkGray, for: .normal)
        deliveryDate?.setOutlineColor(UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0), for: .editing)
        deliveryDate?.translatesAutoresizingMaskIntoConstraints = false
        
        proceBook?.label.text = "Pricebook*"
        proceBook?.setOutlineColor(.darkGray, for: .normal)
        proceBook?.setOutlineColor(UIColor(red: 64/255.0,
                                           green: 197/255.0,
                                           blue: 154/255.0,
                                           alpha: 1.0), for: .editing)
        proceBook?.translatesAutoresizingMaskIntoConstraints = false
        proceBook?.delegate = self
        proceBook?.inputView = UIView()
        
        schemeCode?.label.text = "Enter Scheme Code*"
        schemeCode?.setOutlineColor(.darkGray, for: .normal)
        schemeCode?.setOutlineColor(UIColor(red: 64/255.0,
                                           green: 197/255.0,
                                           blue: 154/255.0,
                                           alpha: 1.0), for: .editing)
        schemeCode?.translatesAutoresizingMaskIntoConstraints = false
        schemeCode?.delegate = self
        schemeCode?.inputView = UIView()
        
        billingCity?.label.text = "City*"
        billingCity?.setOutlineColor(.lightGray, for: .normal)
        billingCity?.setOutlineColor(UIColor(red: 64/255.0,
                                             green: 197/255.0,
                                             blue: 154/255.0,
                                             alpha: 1.0), for: .editing)
        billingCity?.translatesAutoresizingMaskIntoConstraints = false
        
        billingCountry?.label.text = "Country*"
        billingCountry?.setOutlineColor(.lightGray, for: .normal)
        billingCountry?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        billingCountry?.translatesAutoresizingMaskIntoConstraints = false
        
        billingState?.label.text = "State*"
        billingState?.setOutlineColor(.lightGray, for: .normal)
        billingState?.setOutlineColor(UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0), for: .editing)
        billingState?.translatesAutoresizingMaskIntoConstraints = false
        
        billingStreet?.label.text = "Street*"
        billingStreet?.setOutlineColor(.lightGray, for: .normal)
        billingStreet?.setOutlineColor(UIColor(red: 64/255.0,
                                               green: 197/255.0,
                                               blue: 154/255.0,
                                               alpha: 1.0), for: .editing)
        billingStreet?.translatesAutoresizingMaskIntoConstraints = false
        
        billingPinCode?.label.text = "Pin Code*"
        billingPinCode?.setOutlineColor(.lightGray, for: .normal)
        billingPinCode?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        billingPinCode?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingCity?.label.text = "City*"
        shippingCity?.setOutlineColor(.lightGray, for: .normal)
        shippingCity?.setOutlineColor(UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0), for: .editing)
        shippingCity?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingCountry?.label.text = "Country*"
        shippingCountry?.setOutlineColor(.lightGray, for: .normal)
        shippingCountry?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        shippingCountry?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingState?.label.text = "State*"
        shippingState?.setOutlineColor(.lightGray, for: .normal)
        shippingState?.setOutlineColor(UIColor(red: 64/255.0,
                                               green: 197/255.0,
                                               blue: 154/255.0,
                                               alpha: 1.0), for: .editing)
        shippingState?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingStreet?.label.text = "Street*"
        shippingStreet?.setOutlineColor(.lightGray, for: .normal)
        shippingStreet?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        shippingStreet?.translatesAutoresizingMaskIntoConstraints = false
        
        shippingPinCode?.label.text = "Pin Code*"
        shippingPinCode?.setOutlineColor(.lightGray, for: .normal)
        shippingPinCode?.setOutlineColor(UIColor(red: 64/255.0,
                                                 green: 197/255.0,
                                                 blue: 154/255.0,
                                                 alpha: 1.0), for: .editing)
        shippingPinCode?.translatesAutoresizingMaskIntoConstraints = false
        
        let toolbar = createToolbar()
        orderDate?.inputAccessoryView = toolbar
        deliveryDate?.inputAccessoryView = toolbar
    }
        
    func calculateOrderTotals(items: [OrderLineItem]) -> (subtotal: Double, totalDiscount: Double, totalAfterDiscount: Double, grandTotal: Double) {
        var subtotal = 0.0
        var totalDiscount = 0.0
        var totalAfterDiscount = 0.0
        var grandTotal = 0.0
        
        for item in items {
            let salesPrice = Double(item.salesPrice) ?? 0
            let discountType = item.discountType.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            let discountAmountValue = Double(item.discountAmount) ?? 0
            let amountAfterDiscount = Double(item.amountAfterDiscount) ?? 0
            let amountWithGST = Double(item.amountWithGST) ?? 0
            
            var calculatedDiscount = 0.0
            if discountType == "flat" {
                calculatedDiscount = discountAmountValue
            } else if discountType == "%" || discountType == "percent" {
                calculatedDiscount = (salesPrice * discountAmountValue) / 100
            }
            
            subtotal += salesPrice
            subTotalLbl?.text = "\(subtotal)"
            totalDiscount += calculatedDiscount
            discountLbl?.text = "\(totalDiscount)"
            totalAfterDiscount += amountAfterDiscount
            amountAfterDiscountLbl?.text = "\(totalAfterDiscount)"
            withGSTLbl?.text = "\(totalAfterDiscount)"
            grandTotal += amountWithGST
            grandTotalLbl?.text = "\(grandTotal)"
        }
        
        return (subtotal, totalDiscount, totalAfterDiscount, grandTotal)
    }
    
    func createToolbar() -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(dismissPicker))
        toolbar.setItems([doneButton], animated: false)
        toolbar.isUserInteractionEnabled = true
        return toolbar
    }
    
    @objc func dismissPicker() {
        view.endEditing(true)
    }
    
    func configureDatePicker(picker: UIDatePicker, selector: Selector) {
        picker.datePickerMode = .date
        picker.minimumDate = Date()
        if #available(iOS 13.4, *) {
            picker.preferredDatePickerStyle = .wheels
        }
    }

    func toolbarWithDone(selector: Selector) -> UIToolbar {
        let toolbar = UIToolbar()
        toolbar.sizeToFit()
        let doneBtn = UIBarButtonItem(barButtonSystemItem: .done, target: self, action: selector)
        toolbar.setItems([doneBtn], animated: true)
        return toolbar
    }
    
    @objc func orderDateDone() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        let selectedDate = orderDatePickerView.date
        orderDate?.text = formatter.string(from: selectedDate)

        deliveryDatePickerView.minimumDate = selectedDate

        orderDate?.resignFirstResponder()
    }

    @objc func deliveryDateDone() {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        guard let orderText = orderDate?.text,
              let orderVal = formatter.date(from: orderText) else {
            showAlert(message: "Please select Order Date first.")
            deliveryDate?.resignFirstResponder()
            return
        }

        let selectedDeliveryDate = deliveryDatePickerView.date
        if selectedDeliveryDate >= orderVal {
            deliveryDate?.text = formatter.string(from: selectedDeliveryDate)
        } else {
            showAlert(message: "Delivery date cannot be earlier than Order date.")
        }

        deliveryDate?.resignFirstResponder()
    }

    func showAlert(message: String) {
        let alert = UIAlertController(title: "Alert", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @IBAction func orderDateButton(_ sender: UIButton) {
        orderDate?.becomeFirstResponder()
    }

    @IBAction func deliveryDateButton(_ sender: UIButton) {
        if orderDate?.text?.isEmpty ?? true {
            showAlert(message: "Please select Order Date first.")
        } else {
            deliveryDate?.becomeFirstResponder()
        }
    }
    
    @IBAction func billingButtonAction(_ sender: Any) {
        isBillingAddress = !isBillingAddress
    }
    
    @IBAction func shippingButtonAction(_ sender: Any) {
        isShippingAddress = !isShippingAddress
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func submitAction() {
        guard let orderDateText = orderDate?.text, !orderDateText.isEmpty else {
            showAlert(message: "Please select Order Date.")
            return
        }
        
        guard let deliveryDateText = deliveryDate?.text, !deliveryDateText.isEmpty else {
            showAlert(message: "Please select Delivery Date.")
            return
        }
        
        guard let customerId = customer.id, !customerId.isEmpty || !(selectedCustomersId?.isEmpty ?? false) else {
            showAlert(message: "Please select a customer.")
            return
        }
        
        guard let priceBookId = selectedPassbookId, !priceBookId.isEmpty else {
            showAlert(message: "Please select a price book.")
            return
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let order = formatter.date(from: orderDateText),
           let delivery = formatter.date(from: deliveryDateText),
           delivery < order {
            showAlert(message: "Delivery date cannot be earlier than order date.")
            return
        }
        
        if orderLineItems.isEmpty {
            showAlert(message: "Please add at least one product to order.")
            return
        }

        guard let billingStreetText = billingStreet?.text, !billingStreetText.isEmpty else {
            showAlert(message: "Please enter Billing Street.")
            return
        }

        guard let billingCityText = billingCity?.text, !billingCityText.isEmpty else {
            showAlert(message: "Please enter Billing City.")
            return
        }

        guard let billingStateText = billingState?.text, !billingStateText.isEmpty else {
            showAlert(message: "Please enter Billing State.")
            return
        }

        guard let billingCountryText = billingCountry?.text, !billingCountryText.isEmpty else {
            showAlert(message: "Please enter Billing Country.")
            return
        }

        guard let billingPinText = billingPinCode?.text, !billingPinText.isEmpty else {
            showAlert(message: "Please enter Billing Pincode.")
            return
        }

        guard let shippingStreetText = shippingStreet?.text, !shippingStreetText.isEmpty else {
            showAlert(message: "Please enter Shipping Street.")
            return
        }

        guard let shippingCityText = shippingCity?.text, !shippingCityText.isEmpty else {
            showAlert(message: "Please enter Shipping City.")
            return
        }

        guard let shippingStateText = shippingState?.text, !shippingStateText.isEmpty else {
            showAlert(message: "Please enter Shipping State.")
            return
        }

        guard let shippingCountryText = shippingCountry?.text, !shippingCountryText.isEmpty else {
            showAlert(message: "Please enter Shipping Country.")
            return
        }

        guard let shippingPinText = shippingPinCode?.text, !shippingPinText.isEmpty else {
            showAlert(message: "Please enter Shipping Pincode.")
            return
        }
        
        for (i, item) in orderLineItems.enumerated() {
            if item.productId.isEmpty {
                showAlert(message: "Line item \(i + 1) is missing a product.")
                return
            }
            if Int(item.quantity) ?? 0 <= 0 {
                showAlert(message: "Quantity in line item \(i + 1) must be greater than 0.")
                return
            }
        }
        
        let lineItemRecords = orderLineItems.enumerated().map { (index, item) in
            return [
                "CU_Total_Price__c": Double(item.salesPrice) ?? 0.0,
                "RE_Product__c": item.productId,
                "CU_Amount_with_GST__c": Double(item.amountWithGST) ?? 0.0,
                "CU_Amount_After_Discount__c": Double(item.amountAfterDiscount) ?? 0.0,
                "CU_Amount__c": Double(item.amount) ?? 0.0,
                "PI_Discount__c": item.discountType,
                "CU_Discount_Amount__c": Double(item.discountAmount) ?? 0.0,
                "NU_Quantity__c": Int(item.quantity) ?? 0,
                "attributes": [
                    "type": "Sales_Order_Line_Item__c",
                    "referenceId": "ref1\(index + 1)"
                ],
                "CU_List_Price__c": Double(item.listPrice) ?? 0.0,
                "CU_Sales_Price__c": Double(item.salesPrice) ?? 0.0
            ] as [String: Any]
        }
        
        let payload: [String: Any] = [
            "records": [
                [
                    "RE_Account__c": (customer.id?.isEmpty ?? false) ? selectedCustomersId : (customer.id ?? EMPTY),
                    "DA_Order_Delivery_Date__c": deliveryDateText,
                    "RE_Price_Book__c": priceBookId,
                    "DA_Order_Date__c": orderDateText,
                    "attributes": [
                        "type": "Sales_Order__c",
                        "referenceId": "ref1"
                    ],
                    "Sales_Order_Line_Items__r": [
                        "records": lineItemRecords
                    ]
                ]
            ]
        ]
        print("payload::::::\(payload)")
        customerService.sendSalesOrder(param: payload) { error, response, status in
            if status == .success {
                SceneDelegate.getSceneDelegate().window?.makeToast(SALES_ORDER_CREATED)
                self.backAction()
            } else {
                self.showAlert(message: "Failed to submit order.")
            }
        }
    }
    
    @IBAction func addOrderLine() {
        if selectedPassbookId == "" {
            showAlert(message: "Please select pricebook first after that you can add products.")
        } else {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
            let productListVC = storyboard.instantiateViewController(withIdentifier: "ProductListVC") as! ProductListVC
            productListVC.priceId = selectedPassbookId ?? ""
            productListVC.onItemsSaved = { [weak self] items in
                if items.count > 0 {
                    self?.updateTableView(with: items)
                }
            }
            self.navigationController?.pushViewController(productListVC, animated: true)
        }
    }
    
    @IBAction func viewAllSchemeAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Scheme", bundle: storyboardBundle)
        let SchemeListVC = storyboard.instantiateViewController(withIdentifier: "SchemeCodeVC") as! SchemeCodeVC
        SchemeListVC.type = "Order"
        SchemeListVC.completionHandler = { SchemeData in
            self.schemeDict = SchemeData
            self.schemeCode?.text = self.schemeDict.schemeCode
        }
        self.navigationController?.pushViewController(SchemeListVC, animated: true)
    }
    
    func updateTableView(with items: [OrderLineItem]) {
        orderLineItems = items
        self.productDetailsTable?.reloadData()
        calculateOrderTotals(items: orderLineItems)
        let cellHeight: CGFloat = 200
        let totalHeight = CGFloat(orderLineItems.count) * cellHeight
        UIView.animate(withDuration: 0.3) {
            self.tableViewHeightConstraint?.constant = totalHeight + 300
            self.view.layoutIfNeeded()
        }
    }
}

extension CreateSalesOrderController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return orderLineItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = productDetailsTable?.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! ProductDetailCell
        let orderDict = orderLineItems[indexPath.row]
        cell.prodNameLbl?.text = orderDict.productName
        cell.salesPriceLabel?.text = orderDict.salesPrice
        cell.quantityLabel?.text = orderDict.quantity
        cell.finalAmountLabel?.text = orderDict.amount
        cell.amountAfterDiscountLabel?.text = orderDict.amountAfterDiscount
        cell.amountWithGSTLabel?.text = orderDict.amountWithGST
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 200
    }
}

class ProductDetailCell: UITableViewCell {
    @IBOutlet weak var prodNameLbl: UILabel?
    @IBOutlet weak var salesPriceLabel: UILabel?
    @IBOutlet weak var quantityLabel: UILabel?
    @IBOutlet weak var finalAmountLabel: UILabel?
    @IBOutlet weak var amountAfterDiscountLabel: UILabel?
    @IBOutlet weak var amountWithGSTLabel: UILabel?
    @IBOutlet weak var view: UIView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        view?.layer.cornerRadius = 10.0
        view?.layer.masksToBounds = true
        if let vw = view {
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

extension CreateSalesOrderController: UITextFieldDelegate, UITextViewDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == proceBook {
            showDropdown()
            return false
        } else if !isFromCustomer {
            if textField == searchCustomer {
                showCustomersDropdown()
                return false
            }
        }
        return true
    }
    
    func showDropdown() {
        let priceBookNames: [String] = passbook.compactMap { $0.name }
        let priceBookIds: [String] = passbook.compactMap { $0.id }
        print("priceBookNames: \(priceBookNames)")
        print("priceBookIds: \(priceBookIds)")
        priceBookDropDown.anchorView = proceBook
        priceBookDropDown.dataSource = priceBookNames
        priceBookDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            self?.orderLineItems.removeAll()
            self?.productDetailsTable?.reloadData()
            guard index < priceBookIds.count else { return }
            self?.proceBook?.text = item
            let selectedId = priceBookIds[index]
            self?.selectedPassbookId = selectedId
            print("Selected PriceBook ID: \(selectedId)")
        }
        priceBookDropDown.show()
    }
    
    func showCustomersDropdown() {
        let customersNames: [String] = customersArr.compactMap { $0.name }
        let customersIds: [String] = customersArr.compactMap { $0.id }
        print("customersNames: \(customersNames)")
        print("customersIds: \(customersNames)")
        customersDropDown.anchorView = searchCustomer
        customersDropDown.dataSource = customersNames
        customersDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < customersIds.count else { return }
            self?.searchCustomer?.text = item
            let selectedId = customersIds[index]
            self?.selectedCustomersId = selectedId
            print("Selected Customers ID: \(selectedId)")
        }
        customersDropDown.show()
    }
    
    func textViewDidChange(_ textView: UITextView) {
        if textView == remarksTxtView {
            let size = textView.sizeThatFits(CGSize(width: textView.frame.width, height: CGFloat.greatestFiniteMagnitude))
            textView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.constant = size.height
                }
            }
            let currentCount = textView.text.count
            countLbl?.text = "\(currentCount)"
            if textView.text.isEmpty {
                textView.setPlaceholder("Add Remark")
            } else {
                textView.removePlaceholder()
            }
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let updatedTextLength = currentText.count - range.length + text.count
        return updatedTextLength <= 212
    }
}



