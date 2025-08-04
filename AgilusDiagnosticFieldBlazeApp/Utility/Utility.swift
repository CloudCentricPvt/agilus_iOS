//
//  Utility.swift
//  FRATELLI
//
//  Created by Sakshi on 21/10/24.
//

import UIKit
import AssetsLibrary
import AVFoundation
import SalesforceSDKCore

class Utility {
    static var tabbarView: TabbarView?
    static var isMenuOpen : Bool = false
    static var isFromHome : Bool = false
    static var fromOtherScreen : Bool = false
    static var button = UIButton()
    static var containerController : UIViewController?
    static var presentController : UIViewController?
    
    func getActualValue(key : String, dict : [String : Any]) -> String {
        if dict[key] is String {
            return dict[key] as! String
        } else if dict[key] is Int {
            return String(dict[key] as! Int)
        } else if dict[key] is Float {
            return String(format: "%.2f", dict[key] as! Float)
        } else if dict[key] is Double {
            return String(format: "%.2f", dict[key] as! Double)
        } else if dict[key] is Bool {
            return String(dict[key] as! Bool)
        } else {
            return EMPTY
        }
    }
    
    static func getConvertedPoint(_ targetView: UIView, baseView: UIView?) -> CGPoint {
        var pnt = targetView.frame.origin
        if nil == targetView.superview {
            return pnt
        }
        var superView = targetView.superview
        while superView != baseView {
            pnt = superView!.convert(pnt, to: superView!.superview)
            if nil == superView!.superview {
                break
            } else {
                superView = superView!.superview
            }
        }
        return superView!.convert(pnt, to: baseView)
    }
    
    static func gotoTabbar() {
        let storyBoard : UIStoryboard = UIStoryboard(name: "Tabbar", bundle:nil)
        tabbarView = storyBoard.instantiateViewController(withIdentifier: "TabbarView") as? TabbarView
        SceneDelegate.getSceneDelegate().navigationController = UINavigationController(rootViewController: tabbarView ?? TabbarView())
        SceneDelegate.getSceneDelegate().navigationController?.isNavigationBarHidden = true
        SceneDelegate.getSceneDelegate().window!.rootViewController = SceneDelegate.getSceneDelegate().navigationController
    }
    
    static func logoutAction(isRedirectedToLogin: Bool = true) {
        if let currentUser = UserAccountManager.shared.currentUserAccount {
            Defaults.isCheckIn = false
            UserAccountManager.shared.logout(currentUser)
        }
    }
    
    static func gotoPunchInView() {
        let storyBoard : UIStoryboard = UIStoryboard(name: "Home", bundle:nil)
        let viewController = storyBoard.instantiateViewController(withIdentifier: "CheckInVC") as! CheckInVC
        SceneDelegate.getSceneDelegate().navigationController = UINavigationController(rootViewController: viewController)
        SceneDelegate.getSceneDelegate().navigationController?.isNavigationBarHidden = true
        SceneDelegate.getSceneDelegate().window!.rootViewController = SceneDelegate.getSceneDelegate().navigationController
    }
    
//    static func getAllDoctor(outerClosure: @escaping ((Bool) -> ())) -> () {
//        let doctorService = DoctorService()
//        doctorService.getAllDoctor(outerClosure: {error, response, status in
//            if status == .success {
//                GlobalData.allDoctor.removeAll()
//                let dict = response ?? [:]
//                let doctorDictArray = dict["records"] as? [[String : Any]] ?? []
//                for doctorDict in doctorDictArray {
//                    GlobalData.allDoctor.append(Doctor(dict: doctorDict))
//                }
//                outerClosure(true)
//            } else {
//                outerClosure(false)
//            }
//        })
//    }
    
//    static func getAllDoctor(outerClosure: @escaping ((Bool) -> ())) -> () {
//        let doctorService = DoctorService()
//        doctorService.getAllDoctor(outerClosure: { error, response, status in
//            if status == .success {
//                GlobalData.allDoctor.removeAll()
//                let dict = response ?? [:]
//                let doctorDictArray = dict["records"] as? [[String : Any]] ?? []
//                let customerTable = CustomerTable()
//                for doctorDict in doctorDictArray {
//                    let doctor = Doctor(dict: doctorDict)
//                    GlobalData.allDoctor.append(doctor)
//                    customerTable.saveCustomer(doctor)
//                }
//                outerClosure(true)
//            } else {
//                outerClosure(false)
//            }
//        })
//    }
    
    static func getAllDoctor(outerClosure: @escaping ((Bool) -> ())) {
        let doctorService = DoctorService()
        
        doctorService.getAllDoctor { error, response, status in
            if status == .success {
                GlobalData.allDoctor.removeAll()
                
                let dict = response ?? [:]
                let doctorDictArray = dict["records"] as? [[String : Any]] ?? []
                
                let customerTable = CustomerTable()
                
                for doctorDict in doctorDictArray {
                    let doctor = Doctor(dict: doctorDict)
                    GlobalData.allDoctor.append(doctor)
                    customerTable.saveCustomer(doctor) 
                }
                
                outerClosure(true)
            } else {
                print("❌ API Failed: \(error ?? "Unknown error")")
                outerClosure(false)
            }
        }
    }
    
    static func getAllUser(outerClosure: @escaping ((Bool) -> ())) -> () {
        let userWebService = UserWebService()
        userWebService.getUsers(outerClosure: { error, response, status in
            if status == .success {
                GlobalData.allUsers.removeAll()
                let dict = response ?? [:]
                let doctorDictArray = dict["records"] as? [[String : Any]] ?? []
                for doctorDict in doctorDictArray {
                    GlobalData.allUsers.append(UserModel(dict: doctorDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllPassbook(outerClosure: @escaping ((Bool) -> ())) -> () {
        let passbookService = PassbookService()
        passbookService.getAllPassbooks(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allPassbook.removeAll()
                let dict = response ?? [:]
                let passbookDictArray = dict["records"] as? [[String : Any]] ?? []
                for passbookDict in passbookDictArray {
                    GlobalData.allPassbook.append(Passbook(dict: passbookDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
//    static func getAllParentAccounts(outerClosure: @escaping ((Bool) -> ())) -> () {
//        let doctorService = DoctorService()
//        doctorService.getParentIDAccount(outerClosure: {error, response, status in
//            if status == .success {
//                GlobalData.allParentAccount.removeAll()
//                let dict = response ?? [:]
//                let parentAccountDictArray = dict["records"] as? [[String : Any]] ?? []
//                for parentAccountDict in parentAccountDictArray {
//                    GlobalData.allParentAccount.append(ParentAccount(dict: parentAccountDict))
//                }
//                outerClosure(true)
//            } else {
//                outerClosure(false)
//            }
//        })
//    }
    static func getAllParentAccounts(outerClosure: @escaping ((Bool) -> ())) {
        let doctorService = DoctorService()
        doctorService.getParentIDAccount { error, response, status in
            if status == .success {
                GlobalData.allParentAccount.removeAll()
                
                if let parentList = response {
                    for item in parentList {
                        let model = ParentAccount(dict: ["Id": item.id, "Name": item.name])
                        GlobalData.allParentAccount.append(model)
                    }
                    outerClosure(true)
                } else {
                    print("❌ Unexpected response format")
                    outerClosure(false)
                }
            } else {
                outerClosure(false)
            }
        }
    }
    
    static func getAllHeadQuarters(outerClosure: @escaping ((Bool) -> ())) {
        let doctorService = DoctorService()
        doctorService.getHeadQuarters { error, response, status in
            if status == .success {
                GlobalData.allHeadQuaters.removeAll()
                
                if let parentList = response {
                    for item in parentList {
                        let model = HeadQuarters(dict: ["Id": item.id, "Name": item.name])
                        GlobalData.allHeadQuaters.append(model)
                    }
                    outerClosure(true)
                } else {
                    print("❌ Unexpected response format")
                    outerClosure(false)
                }
            } else {
                outerClosure(false)
            }
        }
    }
    
    static func getAllVisits(outerClosure: @escaping ((Bool) -> ())) -> () {
        let visitsWebService = VisitsWebService()
        visitsWebService.getAllVisits(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allVisits.removeAll()
                let dict = response ?? [:]
                let visitDictArray = dict["records"] as? [[String : Any]] ?? []
                for visitDict in visitDictArray {
                    GlobalData.allVisits.append(Visits(dict: visitDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    
    static func getVisitsByTourPlanId(_ visitPlanId: String, completion: @escaping ([VisitModel]) -> Void) {
        let visitsWebService = VisitsWebService()
        visitsWebService.getVisitDataById(visitPlanId: visitPlanId) { error, response, status in
            if status == .success {
                let dict = response ?? [:]
                let visits = (dict["records"] as? [[String: Any]] ?? []).map {
                    VisitModel(dict: $0)
                }
                completion(visits)
            } else {
                completion([])
            }
        }
    }
    
    static func getAllTourPlans(outerClosure: @escaping ((Bool) -> ())) -> () {
        let visitsWebService = VisitsWebService()
        visitsWebService.getAllTourPlans(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allTourPlan.removeAll()
                let dict = response ?? [:]
                let visitDictArray = dict["records"] as? [[String : Any]] ?? []
                for visitDict in visitDictArray {
                    GlobalData.allTourPlan.append(TourPlan(dict: visitDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllTodaysVisits(outerClosure: @escaping (Bool) -> Void) {
        let webService = VisitsWebService()
        webService.getTodaysVisits { errorMsg, response, status in
            guard status == .success,
                  let responseDict = response,
                  let records = responseDict["records"] as? [[String: Any]] else {
                
                outerClosure(false)
                return
            }
            GlobalData.allTodaysVisits.removeAll()
            let visitsTable = TodaysVisitsTable()
            for rec in records {
                let visit = TodaysVisit(dict: rec)
                
                GlobalData.allTodaysVisits.append(visit)
                
                visitsTable.saveVisit(visit)
            }
            outerClosure(true)
        }
    }
    
    static func getAllStocks(outerClosure: @escaping ((Bool) -> ())) -> () {
        let stockWebService = StockWebService()
        stockWebService.getAllStocks(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allStock.removeAll()
                let dict = response ?? [:]
                let stockDictArray = dict["records"] as? [[String : Any]] ?? []
                for stockDict in stockDictArray {
                    GlobalData.allStock.append(Stock(dict: stockDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllStocksLineItems(outerClosure: @escaping ((Bool) -> ())) -> () {
        let stockWebService = StockWebService()
        stockWebService.getAllStocksLineItems(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allStockLineItems.removeAll()
                let dict = response ?? [:]
                let stockDictArray = dict["records"] as? [[String : Any]] ?? []
                for stockDict in stockDictArray {
                    GlobalData.allStockLineItems.append(StockLineItems(dict: stockDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllBeatPlan(outerClosure: @escaping ((Bool) -> ())) -> () {
        let beatPlanWebService = BeatPlanWebService()
        beatPlanWebService.getBeatPlans(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allBeatPlan.removeAll()
                let dict = response ?? [:]
                let returnDictArray = dict["records"] as? [[String : Any]] ?? []
                for returnkDict in returnDictArray {
                    GlobalData.allBeatPlan.append(BeatPlan(dict: returnkDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllBeatPlanByID(id: String, outerClosure: @escaping ((Bool) -> ())) -> () {
        let beatPlanWebService = BeatPlanWebService()
        beatPlanWebService.getBeatPlansByBeatId(beatId: id, outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allBeatPlan.removeAll()
                let dict = response ?? [:]
                let returnDictArray = dict["records"] as? [[String : Any]] ?? []
                for returnkDict in returnDictArray {
                    GlobalData.allBeatPlan.append(BeatPlan(dict: returnkDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllBannerImages(outerClosure: @escaping ((Bool) -> ())) -> () {
        let bannerImageWebService = BannerImageWebService()
        bannerImageWebService.getBannerImages(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allBannerImages.removeAll()
                let dict = response ?? [:]
                let bannerDictArray = dict["records"] as? [[String : Any]] ?? []
                for bannerDict in bannerDictArray {
                    GlobalData.allBannerImages.append(BannerImage(dict: bannerDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllReturns(outerClosure: @escaping ((Bool) -> ())) -> () {
        let returnsWebService = ReturnsWebService()
        returnsWebService.getAllreturns(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allReturns.removeAll()
                let dict = response ?? [:]
                let returnDictArray = dict["records"] as? [[String : Any]] ?? []
                for returnkDict in returnDictArray {
                    GlobalData.allReturns.append(Returns(dict: returnkDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllReturnsLineItems(id: String, outerClosure: @escaping ((Bool) -> ())) -> () {
        let returnsWebService = ReturnsWebService()
        returnsWebService.getAllreturnsLineItmes(id: id, outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allReturnsLineItems.removeAll()
                let dict = response ?? [:]
                let returnDictArray = dict["records"] as? [[String : Any]] ?? []
                for returnkDict in returnDictArray {
                    GlobalData.allReturnsLineItems.append(ReturnsLineItems(dict: returnkDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllContacts(id: String, outerClosure: @escaping ((Bool) -> ())) -> () {
        let contactsWebService = ContactsWebService()
        contactsWebService.getAllContacts(accountId: id, outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allContacts.removeAll()
                let dict = response ?? [:]
                let contactDictArray = dict["records"] as? [[String : Any]] ?? []
                for contactDict in contactDictArray {
                    GlobalData.allContacts.append(Contacts(dict: contactDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
//    static func getAllOrders(id: String, outerClosure: @escaping ((Bool) -> ())) -> () {
//        let customerService = CustomerService()
//        customerService.getAllOrders(accountId: id, outerClosure: {error, response, status in
//            if status == .success {
//                GlobalData.allOrders.removeAll()
//                let dict = response ?? [:]
//                let orderDictArray = dict["records"] as? [[String : Any]] ?? []
//                for orderDict in orderDictArray {
//                    GlobalData.allOrders.append(Order(dict: orderDict))
//                }
//                outerClosure(true)
//            } else {
//                outerClosure(false)
//            }
//        })
//    }
    
    static func getAllZones(outerClosure: @escaping ((Bool) -> ())) -> () {
        let zoneWebService = ZoneWebService()
        zoneWebService.getAllZone(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allZone.removeAll()
                let dict = response ?? [:]
                let zoneDictArray = dict["records"] as? [[String : Any]] ?? []
                for zoneDict in zoneDictArray {
                    GlobalData.allZone.append(Zone(dict: zoneDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllDistributor(outerClosure: @escaping ((Bool) -> ())) -> () {
        let distributorWebService = DistributorWebService()
        distributorWebService.getDistributorAccounts(outerClosure:  {error, response, status in
            if status == .success {
                GlobalData.allDistributor.removeAll()
                let dict = response ?? [:]
                let distributorDictArray = dict["records"] as? [[String : Any]] ?? []
                for distributorDict in distributorDictArray {
                    GlobalData.allDistributor.append(Distributor(dict: distributorDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllApprovals(outerClosure: @escaping ((Bool) -> ())) -> () {
        let approvalWebService = ApprovalWebService()
        approvalWebService.getApprovals(outerClosure:  {error, response, status in
            if status == .success {
                GlobalData.allapproval.removeAll()
                let dict = response ?? [:]
                let approvalDictArray = dict["records"] as? [[String : Any]] ?? []
                for approvalDict in approvalDictArray {
                    GlobalData.allapproval.append(Approval(dict: approvalDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllScheme(isFromHome: Bool, productId: String, type: String, outerClosure: @escaping ((Bool) -> ())) -> () {
        let schemeWebService = SchemeWebService()
        schemeWebService.getSchemes(isFromHome: isFromHome, productId: productId, type: type, outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allScheme.removeAll()
                let dict = response ?? [:]
                let schemeDictArray = dict["records"] as? [[String : Any]] ?? []
                for schemeDict in schemeDictArray {
                    GlobalData.allScheme.append(Scheme(dict: schemeDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAlltasks(outerClosure: @escaping ((Bool) -> ())) -> () {
        let tasksWebService = TasksWebService()
        tasksWebService.getTasks(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allTasks.removeAll()
                let dict = response ?? [:]
                let tasksDictArray = dict["records"] as? [[String : Any]] ?? []
                for tasksDict in tasksDictArray {
                    GlobalData.allTasks.append(Tasks(dict: tasksDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllExpense(outerClosure: @escaping ((Bool) -> ())) -> () {
        let expenseWebService = ExpenseWebService()
        expenseWebService.getExpenses(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allExpense.removeAll()
                let dict = response ?? [:]
                let expenseDictArray = dict["records"] as? [[String : Any]] ?? []
                for expenseDict in expenseDictArray {
                    GlobalData.allExpense.append(Expense(dict: expenseDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getExpenseLineItem(expenseId: String, outerClosure: @escaping ((Bool) -> ())) -> () {
        let expenseWebService = ExpenseWebService()
        expenseWebService.getExpensesLineItem(expenseId: expenseId, outerClosure: { error, response, status in
            if status == .success {
                GlobalData.allExpenseLineItem.removeAll()
                let dict = response ?? [:]
                let expenseLineItemDictArray = dict["records"] as? [[String : Any]] ?? []
                for expenseLineItemDict in expenseLineItemDictArray {
                    GlobalData.allExpenseLineItem.append(ExpenseLineItem(dict: expenseLineItemDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    
    static func getNotes(outerClosure: @escaping ((Bool) -> ())) -> () {
        let notesWebService = NotesWebService()
        notesWebService.getNotes(outerClosure: { error, response, status in
            if status == .success {
                GlobalData.allNotes.removeAll()
                let dict = response ?? [:]
                let notesArray = dict["records"] as? [[String : Any]] ?? []
                for noteDict in notesArray {
                    GlobalData.allNotes.append(Notes(dict: noteDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getProducts(outerClosure: @escaping ((Bool) -> ())) -> () {
        let productsWebService = ProductsWebService()
        productsWebService.getProducts(outerClosure: { error, response, status in
            if status == .success {
                GlobalData.allProducts.removeAll()
                let dict = response ?? [:]
                let productsArray = dict["records"] as? [[String : Any]] ?? []
                for productsDict in productsArray {
                    GlobalData.allProducts.append(Products(dict: productsDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllAttendance(outerClosure: @escaping ((Bool) -> ())) -> () {
        let attendanceWebService = AttendanceWebService()
        attendanceWebService.getAllAttendance(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allAttendance.removeAll()
                let dict = response ?? [:]
                let attendanceDictArray = dict["records"] as? [[String : Any]] ?? []
                for attendanceDict in attendanceDictArray {
                    GlobalData.allAttendance.append(Attendance(dict: attendanceDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }
    
    static func getAllHoliday(outerClosure: @escaping ((Bool) -> ())) -> () {
        let holidayWebService = HolidayWebService()
        holidayWebService.getAllHolidays(outerClosure: {error, response, status in
            if status == .success {
                GlobalData.allHolidays.removeAll()
                let dict = response ?? [:]
                let holidaysDictArray = dict["records"] as? [[String : Any]] ?? []
                for holidaysDict in holidaysDictArray {
                    GlobalData.allHolidays.append(Holiday(dict: holidaysDict))
                }
                outerClosure(true)
            } else {
                outerClosure(false)
            }
        })
    }

    static func getUniqueName() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyyMMddHHmmssSSSS"
        let dateString = dateFormatter.string(from: Date())
        return dateString
    }
    
    static func getStatus(responseCode: Int) -> ResponseStatus {
        switch responseCode {
        case 200, 201, 203, 204:
            return ResponseStatus.success
        case 409:
            return ResponseStatus.alreadyRegister
        case 500:
            return ResponseStatus.error
        case 401:
            return ResponseStatus.tokenExpired
        case 400:
            return ResponseStatus.badRequest
        default:
            return ResponseStatus.error
        }
    }
    
    static func setRightViewController(containerController: UIViewController, childViewController : UIViewController, isAnimated : Bool, fromOtherSCreen : Bool = false ) {
        self.fromOtherScreen = fromOtherSCreen
        presentController = childViewController
        removeAllChildController(containerController: containerController)
        let navigationController = UINavigationController(rootViewController: childViewController)
        navigationController.isNavigationBarHidden = true
        containerController.addChild(navigationController)
        containerController.view.addSubview(navigationController.view)
        navigationController.view.dropShadow(color: UIColor.black, opacity: 1.0, offSet: CGSize(width: -1, height: 1), radius:0.0, scale: true)
        navigationController.didMove(toParent: containerController)
        isMenuOpen = false
        if isAnimated {
            navigationController.view.frame.origin.x = getSideMenuWidth()
            UIView.animate(withDuration: 0.2, animations: {
                navigationController.view.frame.origin.x = 0
            })
        }
    }
    
    static func tokenExpiredAction() {
        
    }
    
    static func removeAllChildController(containerController: UIViewController) {
        for(_, controller) in containerController.children.enumerated() {
            controller.removeFromParent()
            controller.view.removeFromSuperview()
        }
    }
    
    static var overlayView: UIView?
    static var sideBarVC: SideBarViewController?

    static func gotoSideMenu(containerController: UIViewController, isFromHome: Bool = false) {
        fromOtherScreen = false
        self.containerController = containerController
        self.isFromHome = isFromHome
        if isMenuOpen && !isFromHome {
            UIView.animate(withDuration: 0.3, animations: {
                sideBarVC?.view.frame.origin.x = -getSideMenuWidth()
                overlayView?.alpha = 0
            }) { _ in
                sideBarVC?.view.removeFromSuperview()
                sideBarVC?.removeFromParent()
                overlayView?.removeFromSuperview()
                overlayView = nil
                self.isMenuOpen = false
            }
        } else {
            overlayView = UIView(frame: containerController.view.bounds)
            overlayView?.backgroundColor = UIColor.black.withAlphaComponent(0.5)
            overlayView?.alpha = 0
            containerController.view.addSubview(overlayView!)
            let storyboard = UIStoryboard(name: "Home", bundle: nil)
            guard let sideMenu = storyboard.instantiateViewController(withIdentifier: "SideBarViewController") as? SideBarViewController else {
                print("Failed to load SideBarViewController")
                return
            }
            self.sideBarVC = sideMenu
            sideMenu.view.frame = CGRect(x: -getSideMenuWidth(), y: 35, width: getSideMenuWidth(), height: containerController.view.frame.height)
            containerController.addChild(sideMenu)
            containerController.view.addSubview(sideMenu.view)
            sideMenu.didMove(toParent: containerController)
            UIView.animate(withDuration: 0.3, animations: {
                sideMenu.view.frame.origin.x = 0
                overlayView?.alpha = 1
            })
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(dismissSideMenu))
            overlayView?.addGestureRecognizer(tapGesture)

            self.isMenuOpen = true
        }
    }

    @objc static func dismissSideMenu() {
        if !fromOtherScreen {
            guard containerController != nil else { return }
            
            UIView.animate(withDuration: 0.3, animations: {
                sideBarVC?.view.frame.origin.x = -getSideMenuWidth()
                overlayView?.alpha = 0
            }) { _ in
                sideBarVC?.view.removeFromSuperview()
                sideBarVC?.removeFromParent()
                overlayView?.removeFromSuperview()
                overlayView = nil
                self.isMenuOpen = false
            }
        }
    }

    static func getSideMenuWidth() -> CGFloat {
        return 250.0
    }

    
}

