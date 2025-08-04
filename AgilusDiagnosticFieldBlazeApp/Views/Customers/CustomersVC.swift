//
//  CustomersVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 10/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class CustomersVC: UIViewController {
}
//
//    @IBOutlet var tableView: UITableView?
//    @IBOutlet var searchVw: UISearchBar?
//    @IBOutlet var floatingButton: UIButton?
//    @IBOutlet var noDataFoundVw: UIView?
//    @IBOutlet var backBtn: UIButton?
//    var isFromHomeScreen: Bool = false
//    var customer: [Customer] = []
//    
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        setupUI()
//        addTapGestureToDismissKeyboard()
//    }
//    
//    func setupUI() {
//        Utility.getAllCustomers { status in
//            DispatchQueue.main.async {
//                print(status)
//                self.customer = GlobalData.allCustomers
//                self.tableView?.reloadData()
//            }
//        }
//        floatingButton?.layer.cornerRadius = 25
//        searchVw?.delegate = self
//        if isFromHomeScreen {
//            backBtn?.isHidden = false
//        } else {
//            backBtn?.isHidden = true
//        }
//    }
//    
//    func addTapGestureToDismissKeyboard() {
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissKeyboard))
//        tapGesture.cancelsTouchesInView = false
//        view.addGestureRecognizer(tapGesture)
//    }
//    
//    @objc func dismissKeyboard() {
//        view.endEditing(true)
//    }
//    
//    @IBAction func backAction() {
//        self.navigationController?.popViewController(animated: true)
//    }
//    
//    @IBAction func addIconaAction() {
//        let storyboardBundle = Bundle.main
//        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//        let createCustomerVC = storyboard.instantiateViewController(withIdentifier: "CreateCustomerVC") as! CreateCustomerVC
//        self.navigationController?.pushViewController(createCustomerVC, animated: true)
//    }
//}

//extension CustomersVC: UITableViewDelegate, UITableViewDataSource {
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        return GlobalData.allCustomers.count
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        let cell: CustomersCell = tableView.dequeueReusableCell(withIdentifier: "CustomersCell", for: indexPath) as! CustomersCell
//        let customerDict = GlobalData.allCustomers[indexPath.row]
//        cell.nameLabl?.text = customerDict.name
//        cell.accountOwnerLabl?.text = "System Admin"
//        cell.typeLabl?.text = (customerDict.type?.isEmpty == false) ? customerDict.type : "N/A"
//        cell.addOrderBtn?.layer.masksToBounds = false
//        cell.addOrderBtn?.layer.cornerRadius = 7
//        cell.delegate = self
//        return cell
//    }
//    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 168
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        let customerDict = GlobalData.allCustomers[indexPath.row]
//        let storyboardBundle = Bundle.main
//        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//        let customerDetailsVC = storyboard.instantiateViewController(withIdentifier: "CustomerDetailsVC") as! CustomerDetailsVC
//        customerDetailsVC.customerId = customerDict.id ?? EMPTY
//        customerDetailsVC.customer = customerDict
//        self.navigationController?.pushViewController(customerDetailsVC, animated: true)
//    }
//    
//    func addOrderDidSelect(in cell: CustomersCell) {
//        guard let indexPath = tableView?.indexPath(for: cell) else { return }
//        let item = GlobalData.allCustomers[indexPath.row]
//        let storyboardBundle = Bundle.main
//        let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//        let createSalesOrderController = storyboard.instantiateViewController(withIdentifier: "CreateSalesOrderController") as! CreateSalesOrderController
//        createSalesOrderController.customer = item
//        createSalesOrderController.isFromCustomer = true
//        self.navigationController?.pushViewController(createSalesOrderController, animated: true)
//    }
//}

//protocol AddOrderDidSelectCellDelegate: AnyObject {
//    func addOrderDidSelect(in cell: CustomersCell)
//}

//class CustomersCell: UITableViewCell {
//    @IBOutlet var vw: UIView?
//    @IBOutlet var nameLabl: UILabel?
//    @IBOutlet var accountOwnerLabl: UILabel?
//    @IBOutlet var typeLabl: UILabel?
//    @IBOutlet var addOrderBtn: UIButton?
//    @IBOutlet var callBtn: UIButton?
//    @IBOutlet var locationBtn: UIButton?
//    @IBOutlet var whatsappBtn: UIButton?
//    weak var delegate: AddOrderDidSelectCellDelegate?
//    
//    override func awakeFromNib() {
//        super.awakeFromNib()
//        vw?.layer.cornerRadius = 12
//        vw?.layer.borderWidth = 0.5
//        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
//        vw?.layer.masksToBounds = false
//        vw?.dropShadowTableView()
//        addOrderBtn?.addTarget(self, action: #selector(buttonTapped), for: .touchUpInside)
//    }
//    
//    @objc func buttonTapped() {
//        delegate?.addOrderDidSelect(in: self)
//    }
//}

//extension CustomersVC: UISearchBarDelegate {
//    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
//        if searchText.isEmpty {
//            resetSearchResults()
//        } else {
//            filterResults(searchText)
//        }
//        tableView?.reloadData()
//    }
//    
//    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
//        searchBar.resignFirstResponder()
//    }
//    
//    private func resetSearchResults() {
//        GlobalData.allCustomers = customer
//    }
//    
//    private func filterResults(_ searchText: String) {
//        let lowercasedText = searchText.lowercased()
//        GlobalData.allCustomers = customer.filter { model in
//            model.name?.lowercased().contains(lowercasedText) ?? false
//            
//        }
//    }
//}





