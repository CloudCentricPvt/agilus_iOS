//
//  TabbarView.swift
//  FRATELLI
//
//  Created by Sakshi on 21/10/24.
//

import UIKit
import SideMenu

class TabbarView: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setValue(CustomTabBar(), forKey: "tabBar")
        
        tabBar.tintColor = UIColor("3EC59A", alpha: 1)
        tabBar.unselectedItemTintColor = UIColor.darkText
        tabBar.layer.cornerRadius = 20
        tabBar.layer.masksToBounds = true
        
        setupViewControllers()
    }
        
    func setupViewControllers() {
        let storyboard = UIStoryboard(name: "Home", bundle: nil)
        let homeVC = storyboard.instantiateViewController(withIdentifier: "HomeVC") as! HomeVC
        homeVC.tabBarItem = UITabBarItem(title: "Home", image: UIImage(named: "home_unselected"), selectedImage: UIImage(named: "home_selected"))
        
        let VisitsStoryBoard = UIStoryboard(name: "Visits", bundle: nil)
        let visitsVC = VisitsStoryBoard.instantiateViewController(withIdentifier: "VisitsVC") as! VisitsVC
        visitsVC.tabBarItem = UITabBarItem(title: "Todays Tour", image: UIImage(named: "visits_unselected"), selectedImage: UIImage(named: "visits_selected"))
        
        let CustomerStoryBoard = UIStoryboard(name: "Doctor", bundle: nil)
        let doctorsVC = CustomerStoryBoard.instantiateViewController(withIdentifier: "DoctorListVC") as! DoctorListVC
        doctorsVC.isFromHomeScreen = false
        doctorsVC.tabBarItem = UITabBarItem(title: "Doctor/CC", image: UIImage(named: "doctor_unselected"), selectedImage: UIImage(named: "doctor_selected"))
        
        viewControllers = [homeVC, visitsVC, doctorsVC]
    }
}
