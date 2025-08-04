//
//  HomeVC.swift
//  FieldBlaze
//
//  Created by Sakshi on 03/04/25.
//  Copyright © 2025 FieldBlazeOrganizationName. All rights reserved.
//

import UIKit
import FSPagerView
import SideMenu
import MobileSync
import SDWebImage
import CoreLocation

class HomeVC: UIViewController, CLLocationManagerDelegate {
    @IBOutlet weak var actionsCollection: UICollectionView!
    @IBOutlet weak var greenView: UIView!
    @IBOutlet weak var helloUserLbl: UILabel?
    @IBOutlet weak var sideMenuView: UIView?
    @IBOutlet weak var punchInView: UIView!
    @IBOutlet weak var punchButton: UIButton!
    @IBOutlet weak var pagerView: FSPagerView!
    @IBOutlet weak var punchInLabl: UILabel?
    @IBOutlet weak var actionsCollectionHeightConstraint: NSLayoutConstraint?
    var imageNames = ["slider1", "slider2", "slider3"]
    var flag = false
    var str1 = "sakshi"
    var reverseStr = ""
    var bannerImages = [BannerImage]()
    let service = CreateRequestWebService()
    var lattitude: Double = 0.0
    var longitude: Double = 0.0
    let locationManager = CLLocationManager()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        fetchSalesforceUserName()
        actionsCollection.isScrollEnabled = false
        Utility.getAllBannerImages { success in
            if success {
                self.bannerImages = GlobalData.allBannerImages
                let bannerImageNames = self.bannerImages.compactMap { $0.announcementImage }
                self.imageNames.append(contentsOf: bannerImageNames)
                self.pagerView.reloadData()
            }
        }
        
        Utility.getAllDoctor { status in
        }
        helloUserLbl?.text = "Hey, \(Defaults.userName ?? EMPTY)!"
        let statusBarView = UIView(frame: UIApplication.shared.statusBarFrame)
        statusBarView.backgroundColor = UIColor(red: 62.0/255.0,
                                                green: 197.0/255.0,
                                                blue: 154.0/255.0,
                                                alpha: 1)
        view.addSubview(statusBarView)
        if let punchIn = Defaults.punchInTime, !punchIn.isEmpty {
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"
            inputFormatter.locale = Locale(identifier: "en_US_POSIX")
            
            if let date = inputFormatter.date(from: punchIn) {
                let timeFormatter = DateFormatter()
                timeFormatter.dateFormat = "HH:mm:ss"  
                punchInLabl?.text = timeFormatter.string(from: date)
            } else {
                punchInLabl?.text = "--"
            }
        } else {
            punchInLabl?.text = "--"
        }
        sideMenuView?.layer.cornerRadius = 20
        greenView.layer.cornerRadius = 30
        giveShadow(to: punchInView)
        punchButton.layer.cornerRadius = 25
        
        pagerView.dataSource = self
        pagerView.delegate = self
        pagerView.register(FSPagerViewCell.self, forCellWithReuseIdentifier: "cell")
        
        pagerView.isInfinite = true
        
        pagerView.automaticSlidingInterval = 3.0
        
        pagerView.interitemSpacing = -20
        pagerView.itemSize = CGSize(width: pagerView.frame.width * 0.75, height: pagerView.frame.height * 0.9)
        pagerView.transformer = FSPagerViewTransformer(type: .linear)
        
        if flag {
            punchButton.setTitle("Punch In", for: .normal)
        } else {
            punchButton.setTitle("Punch Out", for: .normal)
        }
        
        Utility.getAllTodaysVisits { success in
        }
    }
    
    func checkLocationAuthorization() {
        let status = CLLocationManager.authorizationStatus()
        
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.delegate = self
            locationManager.startUpdatingLocation()
        } else if status == .notDetermined {
            locationManager.delegate = self
            locationManager.requestWhenInUseAuthorization()
        } else {
            print("⚠️ Location permission denied.")
        }
    }

    func locationManager(_ manager: CLLocationManager, didChangeAuthorization status: CLAuthorizationStatus) {
        if status == .authorizedWhenInUse || status == .authorizedAlways {
            locationManager.startUpdatingLocation()
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        updateCollectionViewHeight()
    }
    
    func fetchSalesforceUserName() {
        guard let user = UserAccountManager.shared.currentUserAccount else {
            print("No current user")
            return
        }

        let credentials = user.credentials

        guard let instanceUrl = credentials.instanceUrl,
              let accessToken = credentials.accessToken else {
            print("Missing instance URL or access token")
            return
        }

        let userInfoUrlString = "\(instanceUrl.absoluteString)/services/oauth2/userinfo"
        guard let userInfoUrl = URL(string: userInfoUrlString) else {
            print("Invalid user info URL")
            return
        }

        var request = URLRequest(url: userInfoUrl)
        request.httpMethod = "GET"
        request.setValue("Bearer \(accessToken)", forHTTPHeaderField: "Authorization")

        let task = URLSession.shared.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error fetching user info: \(error.localizedDescription)")
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                print("Status Code: \(httpResponse.statusCode)")
            }

            guard let data = data else {
                print("No data received")
                return
            }

            if let rawString = String(data: data, encoding: .utf8) {
                print("Raw Response String:\n\(rawString)")
            }

            do {
                if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                    print("User Info JSON: \(json)")

                    if let username = json["name"] as? String {
                        Defaults.userName = username
                        print("Saved username: \(username)")
                    } else {
                        print("Username not found in response")
                    }
                } else {
                    print("Response is not a valid JSON dictionary")
                }
            } catch {
                print("JSON parsing error: \(error.localizedDescription)")
            }
        }

        task.resume() 
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last {
            lattitude = location.coordinate.latitude
            longitude = location.coordinate.longitude
            print("📍 Location: \(lattitude), \(longitude)")
            
            locationManager.stopUpdatingLocation()
            
            sendPunchOutRequest()
        }
    }

    private func sendPunchOutRequest() {
        let now = Date()
        let dateOnlyFormatter = DateFormatter()
        dateOnlyFormatter.dateFormat = "yyyy-MM-dd"
        let dateTimeFormatter = DateFormatter()
        dateTimeFormatter.dateFormat = "yyyy-MM-dd'T'HH:mm:ss"

        let dateOnly = dateOnlyFormatter.string(from: now)
        let dateTime = dateTimeFormatter.string(from: now)

        let payload: [String: Any] = [
            "OwnerId": Defaults.userId ?? "",
            "Employee__c": Defaults.userId ?? "",
            "Date__c": dateOnly,
            "PunchOutTime__c": dateTime,
            "Punchout_Location__Latitude__s": lattitude,
            "Punchout_Location__Longitude__s": longitude,
        ]

        print("📦 Punch Out Payload: \(payload)")

        Task {
            await service.createRecord(ofType: "Attendance__c", withFields: payload, onSuccess: { recordId in
                print("✅ Successfully punch Out with ID: \(recordId)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(PUNCHOUT_SUCCESSFULLY)
                    Utility.gotoPunchInView()
                }
            }, onFailure: { errorMessage in
                print("❌ Failed to create record: \(errorMessage)")
                DispatchQueue.main.async {
                    SceneDelegate.getSceneDelegate().window?.makeToast(errorMessage)
                }
            })
        }
    }
    
    @IBAction func punchOutAction() {
        print("🔘 Punch Out button clicked")
        locationManager.delegate = self
        checkLocationAuthorization()
    }
    
    func updateCollectionViewHeight() {
        let numberOfItems = actionCollectionData.count
        let itemsPerRow = 3
        let itemHeight: CGFloat = 100
        let lineSpacing: CGFloat = 10
        let numberOfRows = ceil(CGFloat(numberOfItems) / CGFloat(itemsPerRow))
        let totalHeight = (itemHeight * numberOfRows) + (lineSpacing * (numberOfRows - 1))
        actionsCollectionHeightConstraint?.constant = totalHeight + 100
        view.layoutIfNeeded()
    }
    
    @IBAction func menuAction() {
        let storyboard = UIStoryboard(name: "Home", bundle: nil)
        let dashboardVC = storyboard.instantiateViewController(withIdentifier: "SideBarViewController") as! SideBarViewController
        dashboardVC.additionalSafeAreaInsets.top = 0
        let menu = SideMenuNavigationController(rootViewController: dashboardVC)
        menu.leftSide = true
        menu.menuWidth = UIScreen.main.bounds.width / 1.5
        menu.presentationStyle = .menuSlideIn
        menu.presentationStyle.backgroundColor = .clear
        menu.statusBarEndAlpha = 0
        dashboardVC.completionHandler = { textState in
            self.view.makeToast("Please check your internet connection")
        }
        present(menu, animated: true, completion: nil)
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
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: false)
        if #available(iOS 18.0, *) {
            tabBarController?.setTabBarHidden(false, animated: false)
        } else {
        }
        pagerView.reloadData()
        Utility.getAllTodaysVisits { success in
        }
        Utility.getAllDoctor { status in
        }
    }
    
    func giveShadow(to view: UIView) {
        view.layer.cornerRadius = 12
        view.layer.shadowColor = UIColor.black.cgColor
        view.layer.shadowOpacity = 0.1
        view.layer.shadowOffset = CGSize(width: 0, height: 4)
        view.layer.shadowRadius = 10
        view.layer.masksToBounds = false
    }
}

extension HomeVC: FSPagerViewDataSource, FSPagerViewDelegate {
    func numberOfItems(in pagerView: FSPagerView) -> Int {
        return imageNames.count
    }
    
    func pagerView(_ pagerView: FSPagerView, cellForItemAt index: Int) -> FSPagerViewCell {
        let cell = pagerView.dequeueReusableCell(withReuseIdentifier: "cell", at: index)
        let imagePath = imageNames[index]
        if imagePath.hasPrefix("http") || imagePath.hasPrefix("https") {
            if let url = URL(string: imagePath) {
                cell.imageView?.sd_setImage(with: url, placeholderImage: UIImage(named: "placeholder"))
            }
        } else {
            cell.imageView?.image = UIImage(named: imagePath)
        }
        cell.imageView?.contentMode = .scaleAspectFill
        cell.imageView?.clipsToBounds = true
        return cell
    }
    
    func pagerView(_ pagerView: FSPagerView, didSelectItemAt index: Int) {
        print("Tapped on banner at index: \(index)")
    }
}

extension HomeVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return actionCollectionData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = actionsCollection.dequeueReusableCell(withReuseIdentifier: "cell", for: indexPath) as! ActionCollectionViewCell
        let action = actionCollectionData[indexPath.row]
        cell.actionLabel?.text = action.actionTitle
        cell.actionImage?.image = UIImage(named: action.actionImage)
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: 90, height: 100)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            
        } else if indexPath.row == 1 {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Doctor", bundle: storyboardBundle)
            let orderVC = storyboard.instantiateViewController(withIdentifier: "DoctorListVC") as! DoctorListVC
            orderVC.isFromHomeScreen = true
            self.navigationController?.pushViewController(orderVC, animated: true)
        } else if indexPath.row == 2 {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Attendance", bundle: storyboardBundle)
            let orderVC = storyboard.instantiateViewController(withIdentifier: "AttendanceVC") as! AttendanceVC
            self.navigationController?.pushViewController(orderVC, animated: true)
        } else if indexPath.row == 3 {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "BeatPlan", bundle: storyboardBundle)
            let beatPlanListVC = storyboard.instantiateViewController(withIdentifier: "BeatPlanListVC") as! BeatPlanListVC
            beatPlanListVC.isFromHomeScreen = true
            self.navigationController?.pushViewController(beatPlanListVC, animated: true)
        } else if indexPath.row == 4 {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Visits", bundle: storyboardBundle)
            let beatPlanListVC = storyboard.instantiateViewController(withIdentifier: "VisitPlanListVC") as! VisitPlanListVC
            self.navigationController?.pushViewController(beatPlanListVC, animated: true)
        } else if indexPath.row == 5 {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Task", bundle: storyboardBundle)
            let tasksVC = storyboard.instantiateViewController(withIdentifier: "TaskVC") as! TaskVC
            self.navigationController?.pushViewController(tasksVC, animated: true)
        } else if indexPath.row == 7 {
            let storyboardBundle = Bundle.main
            let storyboard = UIStoryboard(name: "Expenses", bundle: storyboardBundle)
            let beatPlanListVC = storyboard.instantiateViewController(withIdentifier: "ExpensesVC") as! ExpensesVC
            self.navigationController?.pushViewController(beatPlanListVC, animated: true)
        }
    }
}

class ActionCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var actionLabel: UILabel?
    @IBOutlet weak var actionImage: UIImageView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupShadow()
    }
    
    private func setupShadow() {
        contentView.layer.cornerRadius = 10
        contentView.layer.masksToBounds = true
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 5
        layer.shadowOpacity = 0.3
        layer.shadowOpacity = 0.1
        layer.masksToBounds = false
    }
}

