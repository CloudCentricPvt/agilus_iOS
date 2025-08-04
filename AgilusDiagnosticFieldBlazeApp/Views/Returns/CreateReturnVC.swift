//
//  CreateReturnVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 05/06/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import DropDown
import MaterialComponents.MaterialTextControls_OutlinedTextFields
import SalesforceSDKCore

class CreateReturnVC: UIViewController {
    @IBOutlet weak var searchCustomerTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var datetxtFld: MDCOutlinedTextField?
    @IBOutlet weak var producttxtFld: MDCOutlinedTextField?
    @IBOutlet weak var quantitytxtFld: MDCOutlinedTextField?
    @IBOutlet weak var returnTypetxtFld: MDCOutlinedTextField?
    @IBOutlet weak var reasonTxtView: UITextView?
    @IBOutlet weak var addReturnsItemsBtn: UIButton?
    @IBOutlet weak var createReturnsBtn: UIButton?
    @IBOutlet weak var CreateAvilableReturnsBtn: UIButton?
    @IBOutlet weak var ReturnsView: UIView?
    @IBOutlet weak var returnLineItemsView: UIView?
    @IBOutlet weak var tableView: UITableView?
    @IBOutlet weak var tableViewHeight: NSLayoutConstraint?
    @IBOutlet var textCount: UILabel?
    let customerDropDown = DropDown()
    let productDropDown = DropDown()
    let returnTypeDropDown = DropDown()
    var customerArr = [Doctor]()
    var productsArr = [Products]()
    var selectedCustomerId: String? = ""
    var selectedProductId: String? = ""
    var selectedReturnId: String? = ""
    var datePicker = UIDatePicker()
    var stockLineItems: [StockLineItem] = []
    let service = CreateRequestWebService()
    var selectedPicklistValue: String?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setUpUI()
        tableViewHeight?.constant = 0
        returnLineItemsView?.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool) {
//        Task {
//            await CreateRequestWebService.shared.fetchPicklistValues(
//                objectName: "Return_Type__c",
//                fieldNames: ["Return_Type"]
//            )
//        }
    }
    
    func setUpUI() {
        Utility.getAllDoctor { success in
            if success {
                self.customerArr = GlobalData.allDoctor
            }
        }
        
        Utility.getProducts { success in
            if success {
                self.productsArr = GlobalData.allProducts
            }
        }
        addReturnsItemsBtn?.cornerRadius = 25
        createReturnsBtn?.cornerRadius = 25
        CreateAvilableReturnsBtn?.cornerRadius = 25
        
        searchCustomerTxtFld?.label.text = "Select Customer"
        searchCustomerTxtFld?.setOutlineColor(.darkGray, for: .normal)
        searchCustomerTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        searchCustomerTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        searchCustomerTxtFld?.delegate = self
        searchCustomerTxtFld?.inputView = UIView()
        
        datetxtFld?.label.text = "Date"
        datetxtFld?.setOutlineColor(.darkGray, for: .normal)
        datetxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                            green: 197/255.0,
                                            blue: 154/255.0,
                                            alpha: 1.0), for: .editing)
        datetxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        
        producttxtFld?.label.text = "Select Product"
        producttxtFld?.setOutlineColor(.darkGray, for: .normal)
        producttxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                               green: 197/255.0,
                                               blue: 154/255.0,
                                               alpha: 1.0), for: .editing)
        producttxtFld?.translatesAutoresizingMaskIntoConstraints = false
        producttxtFld?.delegate = self
        producttxtFld?.inputView = UIView()
        
        quantitytxtFld?.label.text = "Quantity"
        quantitytxtFld?.setOutlineColor(.darkGray, for: .normal)
        quantitytxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        quantitytxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        returnTypetxtFld?.label.text = "Search Return Type"
        returnTypetxtFld?.setOutlineColor(.darkGray, for: .normal)
        returnTypetxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                  green: 197/255.0,
                                                  blue: 154/255.0,
                                                  alpha: 1.0), for: .editing)
        returnTypetxtFld?.translatesAutoresizingMaskIntoConstraints = false
        returnTypetxtFld?.delegate = self
        returnTypetxtFld?.inputView = UIView()
        
        datePicker.datePickerMode = .date
        datePicker.preferredDatePickerStyle = .wheels
        datePicker.addTarget(self, action: #selector(dateChangedForStart(_:)), for: .valueChanged)
        datetxtFld?.inputView = datePicker
        addTapGestureToDismissKeyboard()
        
        reasonTxtView?.borderWidth = 1
        reasonTxtView?.borderColor = .lightGray
        reasonTxtView?.cornerRadius = 8
    }
    
    func addTapGestureToDismissKeyboard() {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
        tapGesture.cancelsTouchesInView = false
        view.addGestureRecognizer(tapGesture)
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
    
    @objc func dateChangedForStart(_ sender: UIDatePicker) {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        let selectedDateString = formatter.string(from: sender.date)
        datetxtFld?.text = selectedDateString
    }
    
    func validateInputs() -> Bool {
        if (searchCustomerTxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "Customer name is required")
            return false
        }
        if (datetxtFld?.text?.isEmpty ?? true) {
            showValidationAlert(message: "date is required")
            return false
        }
        return true
    }
    
    func showValidationAlert(message: String) {
        let alert = UIAlertController(title: "Validation Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func addStockLineItemsAction( _ sender : UIButton) {
        guard validateInputs() else { return }
        ReturnsView?.isHidden = true
        returnLineItemsView?.isHidden = false
    }
    
    @IBAction func addLineItemToList(_ sender: UIButton) {
        guard let productId = selectedProductId,
              let productName = producttxtFld?.text,
              let quantity = quantitytxtFld?.text,
              !productId.isEmpty,
              !quantity.isEmpty,
              !productName.isEmpty else {
            showValidationAlert(message: "Please select product and enter quantity.")
            return
        }
        
        let lineItem = StockLineItem(productName: productName, productId: productId, quantity:quantity)
        stockLineItems.append(lineItem)
        
        producttxtFld?.text = ""
        quantitytxtFld?.text = ""
        
        ReturnsView?.isHidden = false
        returnLineItemsView?.isHidden = true
        
        tableView?.reloadData()
        tableView?.layoutIfNeeded()
        let height = tableView?.contentSize.height ?? 0
        tableViewHeight?.constant = height + 20
        if stockLineItems.count > 0 {
            addReturnsItemsBtn?.setTitle("Add More Stock Items", for: .normal)
        } else {
            addReturnsItemsBtn?.setTitle("Add Stock Items", for: .normal)
        }
    }
    
    @IBAction func createStockAction( _ sender : UIButton) {
        guard validateInputs() else { return }
        if stockLineItems.count <= 0 {
            showValidationAlert(message: "Please add stock line Items.")
            return
        } else {
            let paylaod = generateStockPayload()
            print(paylaod ?? [:])
            Task {
                await service.createRecord(ofType: "Inventory_Tracking__c", withFields: paylaod ?? [:], onSuccess: { recordId in
                    print("Successfully created record with ID: \(recordId)")
                    DispatchQueue.main.async {
                        SceneDelegate.getSceneDelegate().window?.makeToast(STOCK_CREATED_SUCCESSFULLY)
                        self.backAction()
                    }
                    
                },
                                           onFailure: { errorMessage in
                    print("Failed to create record: \(errorMessage)")
                    DispatchQueue.main.async {
                        SceneDelegate.getSceneDelegate().window?.makeToast(errorMessage)
                    }
                }
                )
            }
        }
    }
    
    func generateStockPayload() -> [String: Any]? {
        guard let customerId = selectedCustomerId,
              let date = datetxtFld?.text,
              !stockLineItems.isEmpty else { return nil }
        
        var lineItemRecords: [[String: Any]] = []
        
        for (index, item) in stockLineItems.enumerated() {
            guard let productId = item.productId,
                  let quantityStr = item.quantity,
                  let quantity = Int(quantityStr) else { continue }
            
            let lineItem: [String: Any] = [
                "attributes": [
                    "type": "Available_Stock__c",
                    "referenceId": "SR1000\(index)"
                ],
                "Product__c": productId,
                "Quantity__c": quantity
            ]
            lineItemRecords.append(lineItem)
        }
        
        let stockHeader: [String: Any] = [
            "attributes": [
                "type": "Inventory_Tracking__c",
                "referenceId": "Inventory_T_1"
            ],
            "Account__c": customerId,
            "Date__c": date,
            "Available_Stocks__r": [
                "records": lineItemRecords
            ]
        ]
        return ["records": [stockHeader]]
    }
}

extension CreateReturnVC: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == searchCustomerTxtFld {
            showCustomerDropdown()
            return false
        } else if textField == producttxtFld {
            showProductsDropdown()
            return false
        } else if textField == returnTypetxtFld {
            showDropdownForReturnType()
            return false
        }
        return true
    }
    
    func showCustomerDropdown() {
        let customerNames: [String] = customerArr.compactMap { $0.name }
        let customerIds: [String] = customerArr.compactMap { $0.id }
        print("customerNames: \(customerNames)")
        print("customerIds: \(customerIds)")
        customerDropDown.anchorView = searchCustomerTxtFld
        customerDropDown.dataSource = customerNames
        customerDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < customerIds.count else { return }
            self?.searchCustomerTxtFld?.text = item
            let selectedId = customerIds[index]
            self?.selectedCustomerId = selectedId
            print("Selected customerIds: \(selectedId)")
        }
        customerDropDown.show()
    }
    
    func showProductsDropdown() {
        let productsNames: [String] = productsArr.compactMap { $0.name }
        let productsIds: [String] = productsArr.compactMap { $0.id }
        print("productsNames: \(productsNames)")
        print("productsIds: \(productsIds)")
        productDropDown.anchorView = producttxtFld
        productDropDown.dataSource = productsNames
        productDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < productsIds.count else { return }
            self?.producttxtFld?.text = item
            let selectedId = productsIds[index]
            self?.selectedProductId = selectedId
            print("Selected productsIds: \(selectedId)")
        }
        productDropDown.show()
    }
    
    func showDropdownForReturnType() {
        let options = CreateRequestWebService.shared.picklistOptionsDict["Return_Type"] ?? []
        let accountLabel = options.map { $0.label }
        let accountValue = options.map { $0.value }

        print("Return_Type Labels: \(accountLabel)")
        print("Return_Type Values: \(accountValue)")

        returnTypeDropDown.anchorView = returnTypetxtFld
        returnTypeDropDown.dataSource = accountValue
        returnTypeDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard index < accountLabel.count else { return }
            self?.returnTypetxtFld?.text = item
            let selectedId = accountLabel[index]
            self?.selectedPicklistValue = selectedId
            print("Selected Return_Type: \(selectedId)")
        }
        returnTypeDropDown.show()
    }
}

extension CreateReturnVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        stockLineItems.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: StockLineItemCell = tableView.dequeueReusableCell(withIdentifier: "StockLineItemCell", for: indexPath) as! StockLineItemCell
        var stockLineItemsDict = stockLineItems[indexPath.row]
        cell.productName?.text = stockLineItemsDict.productName
        cell.quantitytLbl?.text = stockLineItemsDict.quantity
        return cell
    }
    
}

class ReturnCell: UITableViewCell {
    @IBOutlet var productName: UILabel?
    @IBOutlet var quantitytLbl: UILabel?
    @IBOutlet var vw: UIView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}

struct Return {
    var productName: String?
    var productId: String?
    var quantity:String?
}

extension CreateReturnVC: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView == textView {
            let size = textView.sizeThatFits(CGSize(width: textView.frame.width, height: CGFloat.greatestFiniteMagnitude))
            textView.constraints.forEach { constraint in
                if constraint.firstAttribute == .height {
                    constraint.constant = size.height
                }
            }
            let currentCount = textView.text.count
            textCount?.text = "\(currentCount)"
            if textView.text.isEmpty {
                textView.setPlaceholder("Write your reason here...")
            } else {
                textView.removePlaceholder()
            }
        }
    }
    
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
        let currentText = textView.text ?? ""
        let updatedTextLength = currentText.count - range.length + text.count
        return updatedTextLength <= 500
    }
    
}
