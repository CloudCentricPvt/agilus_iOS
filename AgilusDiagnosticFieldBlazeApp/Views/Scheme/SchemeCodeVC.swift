//
//  SchemeCodeVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 21/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class SchemeCodeVC: UIViewController {
    @IBOutlet var tableView: UITableView?
    @IBOutlet var searchVw: UISearchBar?
    @IBOutlet var floatingButton: UIButton?
    @IBOutlet var headerBtnsView: UIView?
    @IBOutlet var headerBtnsViewHeight: NSLayoutConstraint?
    @IBOutlet var allButton: UIButton?
    @IBOutlet var orderButton: UIButton?
    @IBOutlet var productButton: UIButton?
    @IBOutlet var noDataFoundVw: UIView?
    @IBOutlet var minimumOrderValueLbl: UILabel?
    //popup Outlets
    @IBOutlet var schemeVw: UIView?
    @IBOutlet var schemeNameLbl: UILabel?
    @IBOutlet var schemeCodeLbl: UILabel?
    @IBOutlet var schemeStateLbl: UILabel?
    @IBOutlet var schemeTypeLbl: UILabel?
    @IBOutlet var minimumOrderLbl: UILabel?
    @IBOutlet var discountTypeLbl: UILabel?
    @IBOutlet var discountValueLbl: UILabel?
    @IBOutlet var durationLbl: UILabel?
    @IBOutlet var descriptionLbl: UILabel?
    @IBOutlet var applySchemeBtn: UIButton?
    @IBOutlet var cancelBtn: UIButton?
    
    var isFromHomeScreen: Bool = false
    var allEnable: Bool = true
    var orderEnable: Bool = false
    var productEnable: Bool = false
    var scheme: [Scheme] = []
    var typedScheme: [Scheme] = []
    var type: String = ""
    var productId: String = ""
    var selectedScheme: Scheme?
    var completionHandler: ((Scheme) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        addTapGestureToDismissKeyboard()
    }
    
    func setupUI() {
        allButton?.layer.cornerRadius = 13.5
        orderButton?.layer.cornerRadius = 13.5
        productButton?.layer.cornerRadius = 13.5
        allButton?.borderWidth = 1.5
        allButton?.borderColor = UIColor(red: 62.0/255.0,
                                             green: 197.0/255.0,
                                             blue: 154.0/255.0,
                                             alpha: 1)
        allButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                             green: 197.0/255.0,
                                             blue: 154.0/255.0,
                                             alpha: 1)
        allButton?.setTitleColor(.white, for: .normal)
        orderButton?.borderWidth = 1.5
        orderButton?.borderColor = UIColor(red: 62.0/255.0,
                                               green: 197.0/255.0,
                                               blue: 154.0/255.0,
                                               alpha: 1)
        productButton?.borderWidth = 1.5
        productButton?.borderColor = UIColor(red: 62.0/255.0,
                                                 green: 197.0/255.0,
                                                 blue: 154.0/255.0,
                                                 alpha: 1)
        applySchemeBtn?.layer.cornerRadius = 8
        cancelBtn?.layer.cornerRadius = 8
        cancelBtn?.layer.borderWidth = 1
        schemeNameLbl?.layer.cornerRadius = 8
        schemeNameLbl?.backgroundColor = UIColor(red: 64/255.0,
                                                green: 197/255.0,
                                                blue: 154/255.0,
                                                alpha: 1.0)
        schemeVw?.layer.cornerRadius = 10
        Utility.getAllScheme(isFromHome: isFromHomeScreen, productId: productId, type: type) { status in
            DispatchQueue.main.async {
                self.typedScheme = GlobalData.allScheme.filter({ $0.type == self.type })
                self.scheme = GlobalData.allScheme
                self.tableView?.reloadData()
            }
        }
        floatingButton?.layer.cornerRadius = 25
        searchVw?.delegate = self
        if isFromHomeScreen {
            headerBtnsViewHeight?.constant = 40
            headerBtnsView?.isHidden = false
        } else {
            headerBtnsViewHeight?.constant = 0
            headerBtnsView?.isHidden = true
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
    
    @IBAction func optionsBtnAction( _ sender: UIButton) {
        allEnable = false
        orderEnable = false
        productEnable = false
        allButton?.backgroundColor = .white
        allButton?.setTitleColor(UIColor(red: 62.0/255.0,
                                         green: 197.0/255.0,
                                         blue: 154.0/255.0,
                                         alpha: 1), for: .normal)
        orderButton?.backgroundColor = .white
        orderButton?.setTitleColor(UIColor(red: 62.0/255.0,
                                         green: 197.0/255.0,
                                         blue: 154.0/255.0,
                                         alpha: 1), for: .normal)
        productButton?.backgroundColor = .white
        productButton?.setTitleColor(UIColor(red: 62.0/255.0,
                                         green: 197.0/255.0,
                                         blue: 154.0/255.0,
                                         alpha: 1), for: .normal)
        switch sender.tag {
        case 101:
            self.scheme = GlobalData.allScheme
            allEnable = true
            allButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                                 green: 197.0/255.0,
                                                 blue: 154.0/255.0,
                                                 alpha: 1)
            allButton?.setTitleColor(.white, for: .normal)
            self.tableView?.reloadData()
        case 102:
            self.scheme = GlobalData.allScheme.filter({ $0.type == "Order" })
            orderEnable = true
            orderButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                                 green: 197.0/255.0,
                                                 blue: 154.0/255.0,
                                                 alpha: 1)
            orderButton?.setTitleColor(.white, for: .normal)
            self.tableView?.reloadData()
        case 103:
            self.scheme = GlobalData.allScheme.filter({ $0.type == "Product" })
            productEnable = true
            productButton?.backgroundColor = UIColor(red: 62.0/255.0,
                                                 green: 197.0/255.0,
                                                 blue: 154.0/255.0,
                                                 alpha: 1)
            productButton?.setTitleColor(.white, for: .normal)
            self.tableView?.reloadData()
        default:
            break
        }
    }
    
    @IBAction func addIconaAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
        let createCustomerVC = storyboard.instantiateViewController(withIdentifier: "CreateCustomerVC") as! CreateCustomerVC
        self.navigationController?.pushViewController(createCustomerVC, animated: true)
    }
    
    func showCustomView(schemeDict: Scheme) {
        selectedScheme = schemeDict
        let backgroundButton = UIButton(frame: self.view.bounds)
        backgroundButton.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        backgroundButton.tag = 101
        backgroundButton.addTarget(self, action: #selector(dismissCustomView), for: .touchUpInside)
        self.view.addSubview(backgroundButton)
        if schemeVw?.superview == nil {
            schemeVw?.center = self.view.center
            self.view.addSubview(schemeVw ?? UIView())
        }
        schemeVw?.isHidden = false
        schemeVw?.alpha = 0.0
        UIView.animate(withDuration: 0.3) {
            self.schemeVw?.alpha = 1.0
        }
        DispatchQueue.main.async {
            self.setUpPopupUI()
        }
    }
    
    func setUpPopupUI() {
        schemeNameLbl?.text = selectedScheme?.name
        schemeCodeLbl?.text = selectedScheme?.schemeCode
        schemeTypeLbl?.text = "\(selectedScheme?.type ?? EMPTY) Based"
        minimumOrderLbl?.text = "\(Double(selectedScheme?.minimumOrderValue ?? 0.0))"
        discountTypeLbl?.text = selectedScheme?.discountType
        discountValueLbl?.text = "\(Double(selectedScheme?.discountValue ?? 0.0))"
        descriptionLbl?.text = selectedScheme?.description
    }
    
    func formattedDuration(start: String?, end: String?) -> String {
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "yyyy-MM-dd"
        let outputFormatter = DateFormatter()
        outputFormatter.dateFormat = "yyyy/MM/dd"
        if let start = start,
           let end = end,
           let startDate = inputFormatter.date(from: start),
           let endDate = inputFormatter.date(from: end) {
            return "\(outputFormatter.string(from: startDate)) - \(outputFormatter.string(from: endDate))"
        }
        return ""
    }
    
    @IBAction func cancelAction() {
        dismissCustomView()
    }
    
    @IBAction func ApplyAction() {
        dismissCustomView()
        self.navigationController?.popViewController(animated: true)
        completionHandler?(selectedScheme ?? Scheme(dict: [:]))
    }

    @objc func dismissCustomView() {
        self.view.viewWithTag(101)?.removeFromSuperview()
        schemeVw?.removeFromSuperview()
    }
}

extension SchemeCodeVC: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if !isFromHomeScreen {
            return typedScheme.count
        } else {
            return scheme.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell: SchemeCodeCell = tableView.dequeueReusableCell(withIdentifier: "SchemeCodeCell", for: indexPath) as! SchemeCodeCell
        if !isFromHomeScreen {
            let schemeDict = typedScheme[indexPath.row]
            cell.schemeNameLabl?.text = schemeDict.name
            cell.typeLabl?.text = "\(schemeDict.type ?? EMPTY) Based"
            if schemeDict.type == "Order" {
                cell.minimumOrderheaderLabl?.text = "Minimum Order value:"
            } else if schemeDict.type == "Product" {
                cell.minimumOrderheaderLabl?.text = "Minimum product Qty:"
            }
            cell.codeLabl?.text = schemeDict.schemeCode
            cell.minimumOrderValueLabl?.text = "\(Double(schemeDict.minimumOrderValue ?? 0.0))"
            cell.discountTypeLabl?.text = schemeDict.discountType
            cell.discountValueLabl?.text = "\(Double(schemeDict.discountValue ?? 0.0))"
        } else {
            let schemeDict = scheme[indexPath.row]
            cell.schemeNameLabl?.text = schemeDict.name
            cell.typeLabl?.text = "\(schemeDict.type ?? EMPTY) Based"
            if schemeDict.type == "Order" {
                cell.minimumOrderheaderLabl?.text = "Minimum Order value:"
            } else if schemeDict.type == "Product" {
                cell.minimumOrderheaderLabl?.text = "Minimum product Qty:"
            }
            cell.codeLabl?.text = schemeDict.schemeCode
            cell.minimumOrderValueLabl?.text = "\(Double(schemeDict.minimumOrderValue ?? 0.0))"
            cell.discountTypeLabl?.text = schemeDict.discountType
            cell.discountValueLabl?.text = "\(Double(schemeDict.discountValue ?? 0.0))"
            cell.durationLabl?.text = "\(schemeDict.startDate ?? EMPTY) - \(schemeDict.endDate ?? EMPTY)"
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 165
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if !isFromHomeScreen {
            let schemeDict = typedScheme[indexPath.row]
            showCustomView(schemeDict: schemeDict)
        }
    }
}

class SchemeCodeCell: UITableViewCell {
    @IBOutlet var vw: UIView?
    @IBOutlet var schemeNameLabl: UILabel?
    @IBOutlet var activeOrNotLabl: UILabel?
    @IBOutlet var typeLabl: UILabel?
    @IBOutlet var codeLabl: UILabel?
    @IBOutlet var minimumOrderValueLabl: UILabel?
    @IBOutlet var minimumOrderheaderLabl: UILabel?
    @IBOutlet var discountTypeLabl: UILabel?
    @IBOutlet var discountValueLabl: UILabel?
    @IBOutlet var durationLabl: UILabel?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        vw?.layer.cornerRadius = 12
        vw?.layer.borderWidth = 0.5
        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
        vw?.layer.masksToBounds = false
        vw?.dropShadowTableView()
    }
}

extension SchemeCodeVC: UISearchBarDelegate {
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        tableView?.reloadData()
    }
    
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    
    private func resetSearchResults() {
    }
    
    private func filterResults(_ searchText: String) {
    }
}





