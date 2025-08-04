//
//  SideBarViewController.swift
//  FRATELLI
//
//  Created by Sakshi on 28/10/24.
//

import UIKit

class SideBarViewController: UIViewController {
    var completionHandler : (String) -> Void = {_ in }
    @IBOutlet var versionLabl: UILabel?
    @IBOutlet var usernameLbl: UILabel?
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        usernameLbl?.text = Defaults.userName
    }
    
    func checkInternetConnection(storyBoardName : UIViewController) {
        if InternetConnectionManager.isConnectedToNetwork(){
            navigationController?.pushViewController(storyBoardName, animated: true)
        }else{
            self.completionHandler("fd")
            self.dismiss(animated: true)
        }
    }
    
    @IBAction func logoutAction() {
        let checkInalert = UIAlertController(
            title: "Confirmation",
            message: "Are you sure you want to Logout?",
            preferredStyle: .alert
        )
        self.present(checkInalert, animated: true, completion: nil)
        checkInalert.addAction(UIAlertAction(title: "No", style: .cancel, handler: { _ in
            print("Cancel tapped")
        }))
        checkInalert.addAction(UIAlertAction(title: "Yes", style: .default, handler: { _ in
            Utility.logoutAction(isRedirectedToLogin: true)
        }))
    }
    
    @IBAction func proceedAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Visits", bundle: storyboardBundle)
        let addExpenseVC = storyboard.instantiateViewController(withIdentifier: "TodaysVisitDetailVC") as! TodaysVisitDetailVC
       
//        addExpenseVC.completionaHandler = { refreshTableView in
//            self.setUpUI()
//        }
        self.navigationController?.pushViewController(addExpenseVC, animated: true)
        
    }
    
    @IBAction func doctorCCACtion() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Doctor", bundle: storyboardBundle)
        let doctorListVC = storyboard.instantiateViewController(withIdentifier: "DoctorListVC") as! DoctorListVC
        doctorListVC.isFromHomeScreen = true
        self.navigationController?.pushViewController(doctorListVC, animated: true)
        
    }
    
    @IBAction func beatPlanAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "BeatPlan", bundle: storyboardBundle)
        let beatPlanListVC = storyboard.instantiateViewController(withIdentifier: "BeatPlanListVC") as! BeatPlanListVC
        beatPlanListVC.isFromHomeScreen = true
        self.navigationController?.pushViewController(beatPlanListVC, animated: true)
        
    }
    
    @IBAction func dashBoardAction() {
        
        self.dismiss(animated: true)
    }
    
    @IBAction func toursAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Visits", bundle: storyboardBundle)
        let beatPlanListVC = storyboard.instantiateViewController(withIdentifier: "VisitPlanListVC") as! VisitPlanListVC
        self.navigationController?.pushViewController(beatPlanListVC, animated: true)
        
    }
    
    @IBAction func attendenceAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Attendance", bundle: storyboardBundle)
        let orderVC = storyboard.instantiateViewController(withIdentifier: "AttendanceVC") as! AttendanceVC
        self.navigationController?.pushViewController(orderVC, animated: true)
    }
    
    @IBAction func taskAction() {
        let storyboardBundle = Bundle.main
        let storyboard = UIStoryboard(name: "Task", bundle: storyboardBundle)
        let tasksVC = storyboard.instantiateViewController(withIdentifier: "TaskVC") as! TaskVC
        self.navigationController?.pushViewController(tasksVC, animated: true)
        
    }
    
}
