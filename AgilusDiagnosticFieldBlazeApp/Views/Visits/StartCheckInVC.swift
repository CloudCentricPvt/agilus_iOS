//
//  StartCheckInVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 11/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import CoreLocation

class StartCheckInVC: UIViewController, CLLocationManagerDelegate {
    @IBOutlet weak var proceedButton: UIButton?
    @IBOutlet weak var startCheckInView: UIView?
    @IBOutlet weak var goBackToDailyRecord: UIButton?
    @IBOutlet weak var nameLabel: UILabel?
    @IBOutlet weak var timeLabel: UILabel?
    @IBOutlet weak var dateLabel: UILabel?
    @IBOutlet weak var locationLabel: UILabel?
    var todaysVisitDict: TodaysVisit?
    var visitorName: String?
    let locationManager = CLLocationManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        goBackToDailyRecord?.layer.cornerRadius = 10
        startCheckInView?.layer.cornerRadius = 10
        proceedButton?.layer.cornerRadius = 10
        setupUI()
    }
    
    func setupUI() {
        nameLabel?.text = todaysVisitDict?.account?.name
        let now = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yyyy"
        dateLabel?.text = "Current Date: \(dateFormatter.string(from: now))"
        
        let timeFormatter = DateFormatter()
        timeFormatter.dateFormat = "hh:mm:ss a"
        timeLabel?.text = "Time: \(timeFormatter.string(from: now))"
        
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.requestWhenInUseAuthorization()
        locationManager.startUpdatingLocation()
    }
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.first else { return }
        
        let geocoder = CLGeocoder()
        geocoder.reverseGeocodeLocation(location) { placemarks, error in
            if let placemark = placemarks?.first {
                let subLocality = placemark.subLocality ?? ""
                let locality = placemark.locality ?? ""
                self.locationLabel?.text = "Current Location: \(locality) \(subLocality)"
            }
        }
        locationManager.stopUpdatingLocation()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
    }
    
    @IBAction func goBackToDailyRecordTapped(_ sender: Any) {
        self.view.removeFromSuperview()
        self.removeFromParent()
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
}
