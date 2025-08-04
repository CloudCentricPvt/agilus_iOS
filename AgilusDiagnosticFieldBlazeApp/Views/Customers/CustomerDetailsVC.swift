//
//  CustomerDetailsVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 07/05/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit

class CustomerDetailsVC: UIViewController {
}
//
//    @IBOutlet var collectionVw: UICollectionView?
//    @IBOutlet var addressInfoVw: UIView?
//    @IBOutlet var descriptionVw: UIView?
//    @IBOutlet var floatingButton: UIButton?
//    @IBOutlet var addressInfoMainVw: UIView?
//    @IBOutlet var descriptionMainVw: UIView?
//    @IBOutlet var descriptionLbl: UILabel?
//    @IBOutlet var addressInfoHeight: NSLayoutConstraint?
//    @IBOutlet var descriptionHeight: NSLayoutConstraint?
//    @IBOutlet var addressInfoBtn: UIButton?
//    @IBOutlet var descriptionBtn: UIButton?
//    @IBOutlet var accountNameLbl: UILabel?
//    @IBOutlet var accountIdLbl: UILabel?
//    @IBOutlet var mobileLbl: UILabel?
//    @IBOutlet var accountTypeLbl: UILabel?
//    @IBOutlet var whatsappNumberLbl: UILabel?
//    @IBOutlet var firstNameLbl: UILabel?
//    @IBOutlet var lastNameLbl: UILabel?
//    @IBOutlet var panLbl: UILabel?
//    @IBOutlet var gstLbl: UILabel?
//    @IBOutlet var isActiveImgVw: UIImageView?
//    @IBOutlet var isPrimaryImgVw: UIImageView?
//    @IBOutlet var paymentTermsLbl: UILabel?
//    @IBOutlet var priceBookLbl: UILabel?
//    @IBOutlet var zoneLbl: UILabel?
//    @IBOutlet var billingStreetLbl: UILabel?
//    @IBOutlet var billingCityLbl: UILabel?
//    @IBOutlet var billingStateLbl: UILabel?
//    @IBOutlet var billingCountryLbl: UILabel?
//    @IBOutlet var sameAsBillingImgVw: UIImageView?
//    @IBOutlet var shippingStreetLbl: UILabel?
//    @IBOutlet var shippingCityLbl: UILabel?
//    @IBOutlet var shippingZipLbl: UILabel?
//    @IBOutlet var shippingStateLbl: UILabel?
//    @IBOutlet var shippingCountryLbl: UILabel?
//    @IBOutlet var scrollView: UIScrollView?
//    
//    @IBOutlet var tableVw: UIView?
//    @IBOutlet var ordertableVw: UIView?
//    @IBOutlet var tableView: UITableView?
//    @IBOutlet var beatPlanTableView: UITableView?
//    @IBOutlet var orderTableView: UITableView?
//    @IBOutlet var visitsTableView: UITableView?
//    @IBOutlet var stockTableView: UITableView?
//    @IBOutlet var returnsTableView: UITableView?
//    @IBOutlet var searchVw: UISearchBar?
//    @IBOutlet var noDataFoundVw: UIView?
//    
//    var customer = Doctor(dict: [:])
//    var priceBook = [Passbook]()
//    var zone = [Zone]()
//    var parentAccount = [ParentAccount]()
//    var contacts = [Contacts]()
//    var visits = [Visits]()
//    var stocks = [Stock]()
//    var returns = [Returns]()
//    var returnsLineItems = [ReturnsLineItems]()
//    var stockLineItems = [StockLineItems]()
//    var beatPlan = [BeatPlan]()
//    var orders = [Order]()
//    var selectedIndex = 0
//    var customerId: String = EMPTY
//    var isContact: Bool = false
//    var isCustomerDetails: Bool = false
//    var isOrder: Bool = false
//    var isBeatPlan: Bool = false
//    var isVisit: Bool = false
//    var isStocks: Bool = false
//    var isReturns: Bool = false
//    var isSearch: Bool = false
//    var filteredOrders = [Order]()
//    var filteredBeatPlan = [BeatPlan]()
//    var filteredVisits = [Visits]()
//    var filteredStocks = [Stock]()
//    var filteredReturns = [Returns]()
//    var isAddressInfoEnable: Bool = false {
//        didSet {
//            if isAddressInfoEnable {
//                addressInfoVw?.isHidden = false
//                addressInfoHeight?.constant = 549.67
//            } else {
//                addressInfoHeight?.constant = 0
//                addressInfoVw?.isHidden = true
//            }
//        }
//    }
//    
//    var isDescriptionEnable: Bool = false {
//        didSet {
//            if isDescriptionEnable {
//                descriptionVw?.isHidden = false
//                descriptionLbl?.text = customer.description
//            } else {
//                descriptionVw?.isHidden = true
//                descriptionLbl?.text = EMPTY
//            }
//        }
//    }
//    
//    override func viewDidLoad() {
//        super.viewDidLoad()
//        tableView?.rowHeight = UITableView.automaticDimension
//        tableView?.estimatedRowHeight = 100
//        floatingButton?.layer.cornerRadius = 25
//        view.bringSubviewToFront(floatingButton ?? UIButton())
//        floatingButton?.isHidden = true
//        addTapGestureToDismissKeyboard()
//        Utility.getAllPassbook { success in
//            self.priceBook = GlobalData.allPassbook
//        }
//        
//        Utility.getAllZones { success in
//            self.zone = GlobalData.allZone
//        }
//        
////        Utility.getAllParentAccounts { success in
////            self.parentAccount = GlobalData.allParentAccount
////        }
//        
//        Utility.getAllVisits { success in
//            self.visits = GlobalData.allVisits
//            DispatchQueue.main.async {
//                self.fetchVisits()
//            }
//        }
//        
//        Utility.getAllStocks { success in
//            self.stocks = GlobalData.allStock
//            DispatchQueue.main.async {
//                self.fetchStock()
//            }
//        }
//        
//        Utility.getAllReturns { success in
//            self.returns = GlobalData.allReturns
//            DispatchQueue.main.async {
//                self.fetchReturns()
//            }
//        }
//        
//        Utility.getAllReturnsLineItems(id: Defaults.userId ?? EMPTY) { success in
//            self.returnsLineItems = GlobalData.allReturnsLineItems
//        }
//        
//        Utility.getAllContacts(id: customerId) { success in
//            self.contacts = GlobalData.allContacts
//        }
//        
//        Utility.getAllOrders(id: customerId) { success in
//            self.orders = GlobalData.allOrders
//            DispatchQueue.main.async {
//                self.fetchOrders()
//            }
//        }
//        
//        Utility.getCustomerDetails(id: customerId) { success in
//            if success, let firstCustomer = GlobalData.CustomerDetail.first {
//                self.customer = firstCustomer
//                print(self.customer)
//                DispatchQueue.main.async {
//                    self.setupUI()
//                }
//            } else {
//                
//            }
//        }
//        
//        Utility.getAllBeatPlan { success in
//            self.beatPlan = GlobalData.allBeatPlan
//            DispatchQueue.main.async {
//                self.fetchBeatPlan()
//            }
//        }
//    }
//    
//    override func viewWillAppear(_ animated: Bool) {
//        setUpInitialUI()
//        addressInfoMainVw?.dropShadow()
//        descriptionMainVw?.dropShadow()
//    }
//    
//    func fetchOrders() {
//        self.filteredOrders = self.orders
//        self.orderTableView?.reloadData()
//    }
//    
//    func fetchBeatPlan() {
//        self.filteredBeatPlan = self.beatPlan
//        self.beatPlanTableView?.reloadData()
//    }
//    
//    func fetchVisits() {
//        self.filteredVisits = self.visits
//        self.beatPlanTableView?.reloadData()
//    }
//    
//    func fetchStock() {
//        self.filteredStocks = self.stocks
//        self.beatPlanTableView?.reloadData()
//    }
//    
//    func fetchReturns() {
//        self.filteredReturns = self.returns
//        self.beatPlanTableView?.reloadData()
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
//    func setupUI() {
//        searchVw?.isHidden = true
//        noDataFoundVw?.isHidden = true
//        tableVw?.isHidden = true
//        ordertableVw?.isHidden = true
//        scrollView?.isHidden = false
//        accountNameLbl?.text = customer.name
//        accountIdLbl?.text = parentAccount.first(where: { $0.Id == customer.parentId })?.Name
//        mobileLbl?.text = customer.phone
//        accountTypeLbl?.text = customer.type
//        whatsappNumberLbl?.text = customer.ph_WhatsApp_Number__c
//        firstNameLbl?.text = customer.tx_First_Name__c
//        lastNameLbl?.text = customer.tx_Last_Name__c
//        panLbl?.text = customer.tx_PAN__c
//        gstLbl?.text = customer.tx_GST__c
//        if customer.cb_Is_Active__c ?? false {
//            isActiveImgVw?.image = UIImage(named: "addcheck")
//            isActiveImgVw?.isUserInteractionEnabled = false
//        } else {
//            isActiveImgVw?.image = UIImage(named: "uncheck")
//            isActiveImgVw?.isUserInteractionEnabled = false
//        }
//        if customer.cb_Is_Primary__c ?? false {
//            isPrimaryImgVw?.image = UIImage(named: "addcheck")
//            isPrimaryImgVw?.isUserInteractionEnabled = false
//        } else {
//            isPrimaryImgVw?.image = UIImage(named: "uncheck")
//            isPrimaryImgVw?.isUserInteractionEnabled = false
//        }
//        paymentTermsLbl?.text = customer.pi_Payment_Terms__c
//        priceBookLbl?.text = priceBook.first(where: { $0.id == customer.re_Price_Book__c })?.name
//        zoneLbl?.text = zone.first(where: { $0.id == customer.re_Zone__c })?.name
//        billingStreetLbl?.text = customer.billingStreet
//        billingCityLbl?.text = customer.billingCity
//        billingStateLbl?.text = customer.billingState
//        billingCountryLbl?.text = customer.billingCountry
//        if customer.cb_SameAsBilling__c ?? false {
//            sameAsBillingImgVw?.image = UIImage(named: "addcheck")
//            sameAsBillingImgVw?.isUserInteractionEnabled = false
//        } else {
//            sameAsBillingImgVw?.image = UIImage(named: "addcheck")
//            sameAsBillingImgVw?.isUserInteractionEnabled = false
//        }
//        shippingStreetLbl?.text = customer.shippingStreet
//        shippingCityLbl?.text = customer.shippingCity
//        shippingZipLbl?.text = customer.shippingPostalCode
//        shippingCountryLbl?.text = customer.shippingCountry
//    }
//    
//    func setupTableViewUI() {
//        orderTableView?.isHidden = true
//        ordertableVw?.isHidden = true
//        tableView?.isHidden = true
//        tableVw?.isHidden = true
//        if isContact {
//            if contacts.count <= 0 {
//                searchVw?.isHidden = true
//                tableView?.isHidden = true
//                noDataFoundVw?.isHidden = false
//            } else {
//                searchVw?.isHidden = false
//                tableView?.isHidden = false
//                tableVw?.isHidden = false
//                noDataFoundVw?.isHidden = true
//                tableView?.reloadData()
//            }
//        } else if isOrder {
//            if filteredOrders.count <= 0 {
//                if isSearch {
//                    searchVw?.isHidden = false
//                } else {
//                    searchVw?.isHidden = true
//                }
//                orderTableView?.isHidden = true
//                noDataFoundVw?.isHidden = false
//            } else {
//                searchVw?.isHidden = false
//                orderTableView?.isHidden = false
//                ordertableVw?.isHidden = false
//                noDataFoundVw?.isHidden = true
//                orderTableView?.reloadData()
//            }
//        } else if isBeatPlan {
//            if filteredBeatPlan.count <= 0 {
//                if isSearch {
//                    searchVw?.isHidden = false
//                } else {
//                    searchVw?.isHidden = true
//                }
//                tableView?.isHidden = true
//                noDataFoundVw?.isHidden = false
//            } else {
//                searchVw?.isHidden = false
//                tableView?.isHidden = false
//                tableVw?.isHidden = false
//                noDataFoundVw?.isHidden = true
//                tableView?.reloadData()
//            }
//            
//        } else if isVisit {
//            if filteredVisits.count <= 0 {
//                if isSearch {
//                    searchVw?.isHidden = false
//                } else {
//                    searchVw?.isHidden = true
//                }
//                tableView?.isHidden = true
//                noDataFoundVw?.isHidden = false
//            } else {
//                searchVw?.isHidden = false
//                tableView?.isHidden = false
//                tableVw?.isHidden = false
//                noDataFoundVw?.isHidden = true
//                tableView?.reloadData()
//            }
//        } else if isStocks {
//            if filteredStocks.count <= 0 {
//                if isSearch {
//                    searchVw?.isHidden = false
//                } else {
//                    searchVw?.isHidden = true
//                }
//                tableView?.isHidden = true
//                noDataFoundVw?.isHidden = false
//            } else {
//                searchVw?.isHidden = false
//                tableView?.isHidden = false
//                tableVw?.isHidden = false
//                noDataFoundVw?.isHidden = true
//                tableView?.reloadData()
//            }
//        } else if isReturns {
//            if filteredReturns.count <= 0 {
//                if isSearch {
//                    searchVw?.isHidden = false
//                } else {
//                    searchVw?.isHidden = true
//                }
//                tableView?.isHidden = true
//                noDataFoundVw?.isHidden = false
//            } else {
//                searchVw?.isHidden = false
//                tableView?.isHidden = false
//                tableVw?.isHidden = false
//                noDataFoundVw?.isHidden = true
//                tableView?.reloadData()
//            }
//        }
//    }
//    
//    @IBAction func descriptionAction() {
//        isDescriptionEnable = !isDescriptionEnable
//    }
//    
//    @IBAction func addressInfoAction() {
//        isAddressInfoEnable = !isAddressInfoEnable
//    }
//    
//    @IBAction func backAction() {
//        self.navigationController?.popViewController(animated: true)
//    }
//    
//    @IBAction func addIconaAction() {
//        if isContact {
//            let storyboardBundle = Bundle.main
//            let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//            let createContactVC = storyboard.instantiateViewController(withIdentifier: "CreateContactVC") as! CreateContactVC
//            createContactVC.accountId = customerId
//            self.navigationController?.pushViewController(createContactVC, animated: true)
//        } else if isOrder {
//            let storyboardBundle = Bundle.main
//            let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//            let createContactVC = storyboard.instantiateViewController(withIdentifier: "CreateSalesOrderController") as! CreateSalesOrderController
//            createContactVC.customer = customer
//            createContactVC.isFromCustomer = true
//            self.navigationController?.pushViewController(createContactVC, animated: true)
//        }
//    }
//    
//    func setUpInitialUI() {
//        addressInfoHeight?.constant = 0
//        descriptionHeight?.constant = 0
//        descriptionVw?.isHidden = true
//        addressInfoVw?.isHidden = true
//    }
//}

//extension CustomerDetailsVC: UICollectionViewDelegate, UICollectionViewDataSource {
//    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
//        return CustomerDetails.allCases.count
//    }
//    
//    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
//        let cell = collectionVw?.dequeueReusableCell(withReuseIdentifier: "CustomerDetailsCell", for: indexPath) as! CustomerDetailsCell
//        let customerDetails = CustomerDetails.allCases[indexPath.row]
//        cell.lbl?.text = customerDetails.rawValue
//        if selectedIndex == indexPath.row {
//            cell.lbl?.textColor = UIColor(red: 64/255.0,
//                                          green: 197/255.0,
//                                          blue: 154/255.0,
//                                          alpha: 1.0)
//            cell.borderLbl?.backgroundColor = UIColor(red: 64/255.0,
//                                                      green: 197/255.0,
//                                                      blue: 154/255.0,
//                                                      alpha: 1.0)
//        } else {
//            cell.lbl?.textColor = .black
//            cell.borderLbl?.backgroundColor = .clear
//        }
//        return cell
//    }
//    
//    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
//        selectedIndex = indexPath.row
//        collectionVw?.reloadData()
//        
//        isCustomerDetails = false
//        isContact = false
//        isOrder = false
//        isBeatPlan = false
//        isVisit = false
//        isStocks = false
//        isReturns = false
//        
//        scrollView?.isHidden = true
//        tableVw?.isHidden = true
//        ordertableVw?.isHidden = true
//        noDataFoundVw?.isHidden = true
//        floatingButton?.isHidden = false
//        switch selectedIndex {
//        case 0:
//            isCustomerDetails = true
//            scrollView?.isHidden = false
//            floatingButton?.isHidden = true
//        case 1:
//            isContact = true
//            setupTableViewUI()
//        case 2:
//            isOrder = true
//            setupTableViewUI()
//        case 3:
//            isBeatPlan = true
//            setupTableViewUI()
//        case 4:
//            isVisit = true
//            setupTableViewUI()
//        case 5:
//            isStocks = true
//            setupTableViewUI()
//        case 6:
//            isReturns = true
//            setupTableViewUI()
//        default:
//            break
//        }
//        
//    }
//}

//class CustomerDetailsCell: UICollectionViewCell {
//    @IBOutlet var lbl: UILabel?
//    @IBOutlet var borderLbl: UILabel?
//}

//extension CustomerDetailsVC: UITableViewDelegate, UITableViewDataSource {
//    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        switch selectedIndex {
//        case 0:
//            return 0
//        case 1:
//            return contacts.count
//        case 2:
//            return filteredOrders.count
//        case 3:
//            return filteredBeatPlan.count
//        case 4:
//            return filteredVisits.count
//        case 5:
//            return filteredStocks.count
//        case 6:
//            return filteredReturns.count
//        default:
//            return GlobalData.allCustomers.count
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        if isContact {
//            let contactDict = contacts[indexPath.row]
//            guard let cell = tableView.dequeueReusableCell(withIdentifier: "CustomerDetailCell", for: indexPath) as? CustomerDetailCell else {
//                
//                return UITableViewCell()
//            }
//            cell.rightFirstLbl?.text = ""
//            cell.reqApprovalBtn?.isHidden = true
//            cell.nameLabl?.text = "\(contactDict.name ?? "")"
//            cell.secondLabl?.text = contactDict.department
//            cell.thirdLbl?.text = contactDict.email
//            cell.rightBottomLabl?.text = ""
//            return cell
//        }
//        
//        if isOrder {
//            let orderDict = filteredOrders[indexPath.row]
//            print(orderDict)
//            guard let cell = tableView.dequeueReusableCell(withIdentifier: "CustomerDetailOrderCell", for: indexPath) as? CustomerDetailOrderCell else {
//                return UITableViewCell()
//            }
//            cell.orderNumberLbl?.text = orderDict.name
//            cell.orderDateLbl?.text = orderDict.daOrderDate
//            cell.customerNameLbl?.text = parentAccount.first(where: { $0.Id == orderDict.reAccount?.id })?.Name
//            cell.salesPersonLbl?.text = orderDict.salesPerson?.name == nil ? "" : orderDict.salesPerson?.name
//            
//            if let amount = orderDict.totalAmount {
//                cell.priceLbl?.text = "$\(String(format: "%.2f", amount))"
//            } else {
//                cell.priceLbl?.text = "$0.00"
//            }
//            return cell
//            
//        }
//        
//        if isBeatPlan {
//            let beatPlanDict = filteredBeatPlan[indexPath.row]
//            guard let cell = tableView.dequeueReusableCell(withIdentifier: "CustomerDetailCell", for: indexPath) as? CustomerDetailCell else {
//                
//                return UITableViewCell()
//            }
//            
//            cell.nameLabl?.text = "\(beatPlanDict.name ?? "")"
//            cell.secondLabl?.text = ""
//            cell.thirdLbl?.text = "Beat Type"
//            cell.rightBottomLabl?.text = beatPlanDict.beatTypePI
//            cell.rightFirstLbl?.text = ""
//            
//            return cell
//        }
//        
//        if isVisit {
//            let visitDict = filteredVisits[indexPath.row]
//            guard let cell = tableView.dequeueReusableCell(withIdentifier: "CustomerDetailCell", for: indexPath) as? CustomerDetailCell else {
//                
//                return UITableViewCell()
//            }
//            
//            cell.nameLabl?.text = "\(visitDict.name ?? "")"
//            cell.secondLabl?.text = ""
//            cell.rightBottomLabl?.text = ""
//            cell.thirdLbl?.text = visitDict.dateDA
//            if visitDict.visitApprovalStatus == nil {
//                cell.reqApprovalBtn?.isHidden = false
//                cell.rightFirstLbl?.text = ""
//            } else if visitDict.visitApprovalStatus == "Pending" {
//                cell.rightFirstLbl?.text = visitDict.visitApprovalStatus
//                cell.reqApprovalBtn?.isHidden = true
//            } else if visitDict.visitApprovalStatus == "Approved" {
//                cell.rightFirstLbl?.text = ""
//                cell.reqApprovalBtn?.isHidden = true
//            }
//            
//            return cell
//        }
//        
//        if isStocks {
//            let stocksDict = filteredStocks[indexPath.row]
//            guard let cell = tableView.dequeueReusableCell(withIdentifier: "CustomerDetailCell", for: indexPath) as? CustomerDetailCell else {
//                
//                return UITableViewCell()
//            }
//            cell.rightFirstLbl?.text = ""
//            cell.reqApprovalBtn?.isHidden = true
//            cell.nameLabl?.text = "\(stocksDict.name ?? "")"
//            cell.secondLabl?.text = stocksDict.date
//            cell.thirdLbl?.text = stocksDict.account?.name
//            cell.rightBottomLabl?.text = ""
//            
//            return cell
//        }
//        
//        if isReturns {
//            let returnsDict = filteredReturns[indexPath.row]
//            guard let cell = tableView.dequeueReusableCell(withIdentifier: "CustomerDetailCell", for: indexPath) as? CustomerDetailCell else {
//                
//                return UITableViewCell()
//            }
//            cell.rightFirstLbl?.text = ""
//            cell.reqApprovalBtn?.isHidden = true
//            cell.nameLabl?.text = "\(returnsDict.account?.name ?? "")"
//            cell.secondLabl?.text = ""
//            cell.thirdLbl?.text = returnsDict.date
//            
//            return cell
//        }
//        return UITableViewCell()
//    }
//    
//    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        switch selectedIndex {
//        case 0:
//            return 0
//        case 1:
//            return 120
//        case 2:
//            return 145
//        case 3:
//            return 120
//        case 4:
//            return 120
//        case 5:
//            return 120
//        case 6:
//            return 120
//        default:
//            return 120
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        if isOrder {
//            let orderDict = orders[indexPath.row]
//            let storyboardBundle = Bundle.main
//            let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//            let customerDetailsVC = storyboard.instantiateViewController(withIdentifier: "OrderDetailsVC") as! OrderDetailsVC
//            customerDetailsVC.customer = customer
//            customerDetailsVC.order = orderDict
//            self.navigationController?.pushViewController(customerDetailsVC, animated: true)
//        } else if isBeatPlan {
//            let beatPlanDict = beatPlan[indexPath.row]
//            let storyboardBundle = Bundle.main
//            let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//            let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as! DetailVC
//            detailVC.beatPlan = beatPlanDict
//            detailVC.isBeatPlan = true
//            detailVC.customer = customer
//            self.navigationController?.pushViewController(detailVC, animated: true)
//        } else if isVisit {
//            let visitsDict = visits[indexPath.row]
//            let storyboardBundle = Bundle.main
//            let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//            let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as! DetailVC
//            detailVC.visit = visitsDict
//            detailVC.isVisit = true
//            detailVC.customer = customer
//            self.navigationController?.pushViewController(detailVC, animated: true)
//        } else if isStocks {
//            let stocksDict = stocks[indexPath.row]
//            let stockLineItemsDict = stockLineItems[indexPath.row]
//            let storyboardBundle = Bundle.main
//            let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//            let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as! DetailVC
//            detailVC.stock = stocksDict
//            detailVC.isStock = true
//            detailVC.customer = customer
//            detailVC.stockLineItems = stockLineItemsDict
//            self.navigationController?.pushViewController(detailVC, animated: true)
//        } else if isReturns {
//            let returnsDict = returns[indexPath.row]
//            let returnsLineItemsDict = returnsLineItems[indexPath.row]
//            let storyboardBundle = Bundle.main
//            let storyboard = UIStoryboard(name: "Customers", bundle: storyboardBundle)
//            let detailVC = storyboard.instantiateViewController(withIdentifier: "DetailVC") as! DetailVC
//            detailVC.returns = returnsDict
//            detailVC.isReturns = true
//            detailVC.customer = customer
//            detailVC.returnsLineItems = returnsLineItemsDict
//            self.navigationController?.pushViewController(detailVC, animated: true)
//        }
//    }
//    
//    func tableView(_ tableView: UITableView, estimatedHeightForRowAt indexPath: IndexPath) -> CGFloat {
//        return 70
//    }
//}

//class CustomerDetailCell: UITableViewCell {
//    @IBOutlet var vw: UIView?
//    @IBOutlet var nameLabl: UILabel?
//    @IBOutlet var secondLabl: UILabel?
//    @IBOutlet var rightFirstLbl: UILabel?
//    @IBOutlet var thirdLbl: UILabel?
//    @IBOutlet var rightBottomLabl: UILabel?
//    @IBOutlet var reqApprovalBtn: UIButton?
//    
//    override func awakeFromNib() {
//        super.awakeFromNib()
//        vw?.layer.cornerRadius = 12
//        vw?.layer.borderWidth = 0.5
//        reqApprovalBtn?.layer.masksToBounds = false
//        reqApprovalBtn?.layer.cornerRadius = 8
//        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
//        vw?.layer.masksToBounds = false
//        vw?.dropShadowTableView()
//    }
//}

//class CustomerDetailOrderCell: UITableViewCell {
//    @IBOutlet var vw: UIView?
//    @IBOutlet var orderNumberLbl: UILabel?
//    @IBOutlet var orderDateLbl: UILabel?
//    @IBOutlet var customerNameLbl: UILabel?
//    @IBOutlet var salesPersonLbl: UILabel?
//    @IBOutlet var priceLbl: UILabel?
//    
//    override func awakeFromNib() {
//        super.awakeFromNib()
//        vw?.layer.cornerRadius = 12
//        vw?.layer.borderWidth = 0.5
//        vw?.layer.borderColor = UIColor(hex: "#E3E3E3")?.cgColor
//        vw?.layer.masksToBounds = false
//        vw?.dropShadowTableView()
//    }
//}

//extension CustomerDetailsVC: UISearchBarDelegate {
//    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
//        if searchText.isEmpty {
//            resetSearchResults()
//        } else {
//            filterResults(searchText)
//        }
//        isSearch = true
//        setupTableViewUI()
//    }
//    
//    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
//        searchBar.resignFirstResponder()
//    }
//    
//    private func resetSearchResults() {
//        if isOrder {
//            filteredOrders = orders
//        } else if isBeatPlan {
//            filteredBeatPlan = beatPlan
//        } else if isVisit {
//            filteredVisits = visits
//        } else if isStocks {
//            filteredStocks = stocks
//        } else if isReturns {
//            filteredReturns = returns
//        }
//    }
//    
//    private func filterResults(_ searchText: String) {
//        let lowercasedText = searchText.lowercased()
//        if isOrder {
//            filteredOrders = orders.filter { $0.name?.lowercased().contains(lowercasedText) ?? false }
//        } else if isBeatPlan {
//            filteredBeatPlan = beatPlan.filter { $0.name?.lowercased().contains(lowercasedText) ?? false }
//        } else if isVisit {
//            filteredVisits = visits.filter { $0.name?.lowercased().contains(lowercasedText) ?? false }
//        } else if isStocks {
//            filteredStocks = stocks.filter { $0.name?.lowercased().contains(lowercasedText) ?? false }
//        } else if isReturns {
//            filteredReturns = returns.filter { $0.name?.lowercased().contains(lowercasedText) ?? false }
//        }
//    }
//}
