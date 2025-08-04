//
//  OrderLineItemVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 01/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import DropDown
import MaterialComponents.MaterialTextControls_OutlinedTextFields

class OrderLineItemVC: UIViewController {
    @IBOutlet weak var listPriceTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var salesPriceTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var quantityTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var schemeCodeTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var discountTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var discountAmountTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var amountTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var amountAfterDiscountTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var amountAfterGSTTxtFld: MDCOutlinedTextField?
    @IBOutlet weak var submitBtn: UIButton?
    @IBOutlet weak var applyBtn: UIButton?
    let discountDropDown = DropDown()
    var productData = ProductByPriceBook()
    var discountDropDownArr = ["flat", "%"]
    var onSave: ((OrderLineItem) -> Void)?
    var existingItems: [OrderLineItem] = []
    var schemeDict = Scheme(dict: [:])
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupTextFields()
        addTapGestureToDismissKeyboard()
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
        submitBtn?.layer.cornerRadius = 25.0
        submitBtn?.layer.masksToBounds = true
        applyBtn?.layer.cornerRadius = 8.0
        applyBtn?.layer.masksToBounds = true
        listPriceTxtFld?.label.text = "List Price"
        listPriceTxtFld?.setOutlineColor(.darkGray, for: .normal)
        listPriceTxtFld?.setOutlineColor(.lightGray, for: .editing)
        listPriceTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        listPriceTxtFld?.text = productData.cuListPrice
        self.listPriceTxtFld?.isEnabled = false
        
        salesPriceTxtFld?.label.text = "Sales Price"
        salesPriceTxtFld?.setOutlineColor(.darkGray, for: .normal)
        salesPriceTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                  green: 197/255.0,
                                                  blue: 154/255.0,
                                                  alpha: 1.0), for: .editing)
        salesPriceTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        salesPriceTxtFld?.text = productData.cuListPrice
        
        schemeCodeTxtFld?.label.text = "Scheme Code"
        schemeCodeTxtFld?.setOutlineColor(.darkGray, for: .normal)
        schemeCodeTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                  green: 197/255.0,
                                                  blue: 154/255.0,
                                                  alpha: 1.0), for: .editing)
        schemeCodeTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        quantityTxtFld?.label.text = "Quantity"
        quantityTxtFld?.setOutlineColor(.darkGray, for: .normal)
        quantityTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        quantityTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        quantityTxtFld?.text = "1"
        
        discountTxtFld?.label.text = "Discount"
        discountTxtFld?.setOutlineColor(.darkGray, for: .normal)
        discountTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0), for: .editing)
        discountTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        discountTxtFld?.delegate = self
        discountTxtFld?.inputView = UIView()
        
        discountAmountTxtFld?.label.text = "Discount Amount"
        discountAmountTxtFld?.setOutlineColor(.darkGray, for: .normal)
        discountAmountTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        discountAmountTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        
        amountTxtFld?.label.text = "Amount"
        amountTxtFld?.setOutlineColor(.darkGray, for: .normal)
        amountTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                              green: 197/255.0,
                                              blue: 154/255.0,
                                              alpha: 1.0), for: .editing)
        amountTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        amountTxtFld?.text = productData.cuListPrice
        self.amountTxtFld?.isEnabled = false
        if discountTxtFld?.text?.isEmpty ?? true {
            discountDropDown.selectRow(at: 0)
            discountTxtFld?.text = discountDropDownArr[0]
            print("Default Discount Type: \(discountDropDownArr[0])")
        }
        
        amountAfterDiscountTxtFld?.label.text = "Amount After Discount"
        amountAfterDiscountTxtFld?.setOutlineColor(.darkGray, for: .normal)
        amountAfterDiscountTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                           green: 197/255.0,
                                                           blue: 154/255.0,
                                                           alpha: 1.0), for: .editing)
        amountAfterDiscountTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        amountAfterDiscountTxtFld?.text = productData.cuListPrice
        self.amountAfterDiscountTxtFld?.isEnabled = false
        
        amountAfterGSTTxtFld?.label.text = "Amount with GST"
        amountAfterGSTTxtFld?.setOutlineColor(.darkGray, for: .normal)
        amountAfterGSTTxtFld?.setOutlineColor(UIColor(red: 64/255.0,
                                                      green: 197/255.0,
                                                      blue: 154/255.0,
                                                      alpha: 1.0), for: .editing)
        amountAfterGSTTxtFld?.translatesAutoresizingMaskIntoConstraints = false
        amountAfterGSTTxtFld?.text = productData.cuListPrice
        self.amountAfterGSTTxtFld?.isEnabled = false
        
        salesPriceTxtFld?.addTarget(self, action: #selector(textFieldsDidChange), for: .editingChanged)
        quantityTxtFld?.addTarget(self, action: #selector(textFieldsDidChange), for: .editingChanged)
        discountAmountTxtFld?.addTarget(self, action: #selector(textFieldsDidChange), for: .editingChanged)
        
    }
    
    func getOrderLineItemData() {
        let item = OrderLineItem(
            productName: productData.product?.name ?? "",
            productId: productData.product?.id ?? "",
            listPrice: listPriceTxtFld?.text ?? "",
            salesPrice: salesPriceTxtFld?.text ?? "",
            quantity: quantityTxtFld?.text ?? "",
            discountType: discountTxtFld?.text ?? "",
            discountAmount: discountAmountTxtFld?.text ?? "",
            amount: amountTxtFld?.text ?? "",
            amountAfterDiscount: amountAfterDiscountTxtFld?.text ?? "",
            amountWithGST: amountAfterGSTTxtFld?.text ?? ""
        )
        
        let isDuplicate = existingItems.contains(where: { $0.productName == item.productName })
        if isDuplicate {
            let alert = UIAlertController(title: "Duplicate Product", message: "This product has already been added.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
            present(alert, animated: true, completion: nil)
            return
        }
        onSave?(item)
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func backAction() {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func addItemToCart() {
        getOrderLineItemData()
    }
    
    @IBAction func viewAllSchemeAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Scheme", bundle: storyboardBundle)
        let SchemeListVC = storyboard.instantiateViewController(withIdentifier: "SchemeCodeVC") as! SchemeCodeVC
        SchemeListVC.type = "Product"
        SchemeListVC.productId = productData.product?.id ?? EMPTY
        SchemeListVC.completionHandler = { SchemeData in
            self.schemeDict = SchemeData
            self.schemeCodeTxtFld?.text = self.schemeDict.schemeCode
            self.applyScheme()
        }
        self.navigationController?.pushViewController(SchemeListVC, animated: true)
    }
    
    func applyScheme() {
        if let raw = schemeDict.discountType,
           let type = SchemeDiscountType(rawValue: raw) {
            if let minQuantity = schemeDict.minimumQuantity,
               let quantityText = quantityTxtFld?.text,
               let quantity = Double(quantityText) {
                switch type {
                case .flat:
                    if minQuantity >= quantity {
                        print("Flat discount")
                    }
                case .percentage:
                    if minQuantity >= quantity {
                        print("Percentage discount")
                    }
                case .quantity:
                    if minQuantity >= quantity {
                        print("quantity discount")
                        break
                    }
                }
            } else {
                print("Invalid quantity or missing data")
            }
        } else {
            print("Invalid or nil discount type")
        }
    }
}

extension OrderLineItemVC: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        if textField == discountTxtFld {
            showDiscountTypeDropdown()
            return false
        }
        return true
    }
    
    func showDiscountTypeDropdown() {
        discountDropDown.anchorView = discountTxtFld
        discountDropDown.dataSource = discountDropDownArr
        
        discountDropDown.selectRow(at: 0)
        discountTxtFld?.text = discountDropDownArr[0]
        print("Default Discount Type: \(discountDropDownArr[0])")
        
        discountDropDown.selectionAction = { [weak self] (index: Int, item: String) in
            self?.discountTxtFld?.text = item
            print("Selected Discount Type: \(item)")
        }
        
        discountDropDown.show()
    }
    
    @objc func textFieldsDidChange() {
        calculateAmounts()
    }
    
    func calculateAmounts() {
        guard let salesPriceText = salesPriceTxtFld?.text,
              let quantityText = quantityTxtFld?.text,
              let salesPrice = Double(salesPriceText),
              let quantity = Double(quantityText) else {
            clearAmounts()
            return
        }
        
        let baseAmount = salesPrice * quantity
        
        var discountAmount = 0.0
        if let discountText = discountAmountTxtFld?.text,
           let discountValue = Double(discountText),
           let discountType = discountTxtFld?.text?.lowercased() {
            
            if discountType == "flat" {
                discountAmount = discountValue
            } else if discountType == "%" {
                discountAmount = (discountValue / 100.0) * baseAmount
            }
        }
        
        let amountAfterDiscount = max(baseAmount - discountAmount, 0.0)
        let gstRate = 18.0
        let gstAmount = (gstRate / 100.0) * amountAfterDiscount
        _ = amountAfterDiscount + gstAmount
        
        amountTxtFld?.text = formatNumber(baseAmount)
        amountAfterDiscountTxtFld?.text = formatNumber(amountAfterDiscount)
        amountAfterGSTTxtFld?.text = formatNumber(amountAfterDiscount)
    }
    
    func clearAmounts() {
        amountTxtFld?.text = ""
        amountAfterDiscountTxtFld?.text = ""
        amountAfterGSTTxtFld?.text = ""
    }
    
    func formatNumber(_ value: Double) -> String {
        return String(format: "%.2f", value)
    }
}

struct OrderLineItem {
    var productName: String
    var productId: String
    var listPrice: String
    var salesPrice: String
    var quantity: String
    var discountType: String
    var discountAmount: String
    var amount: String
    var amountAfterDiscount: String
    var amountWithGST: String
}




