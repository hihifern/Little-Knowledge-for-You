import UIKit

class HomeViewControlle: UIViewController {
    private let categories: [Int: (name: String, icon: String)] = [
        1: ("General", "square.grid.2x2"),
        2: ("Geography", "globe.americas"),
        3: ("History", "book.closed"),
        4: ("Language", "character.book.closed"),
        5: ("Science", "atom"),
        6: ("Weird Facts", "sparkles")
    ]

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationItem.backButtonTitle = "Back"
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        AppDatabase.shared.checkAndUnlockAchievement(title: "First Step", on: self)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        guard let scrollView = findScrollView(in: view),
              let stackView = scrollView.subviews.compactMap({ $0 as? UIStackView }).first else { return }

        scrollView.isHidden = false
        scrollView.alpha = 1
        scrollView.clipsToBounds = true
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.isScrollEnabled = true
        scrollView.frame = CGRect(x: 15, y: 400, width: view.bounds.width - 30, height: 106)

        stackView.isHidden = false
        stackView.alpha = 1
        stackView.axis = .horizontal
        stackView.alignment = .center
        stackView.distribution = .fill
        stackView.spacing = 10

        var contentWidth: CGFloat = 0
        for arrangedView in stackView.arrangedSubviews {
            guard let button = arrangedView as? UIButton,
                  let category = categories[button.tag] else {
                arrangedView.isHidden = true
                continue
            }

            arrangedView.isHidden = false
            let font = UIFont.systemFont(ofSize: 14, weight: .medium)
            let titleWidth = (category.name as NSString).size(withAttributes: [.font: font]).width
            let buttonWidth = ceil(max(98, titleWidth + 28))

            var configuration = UIButton.Configuration.tinted()
            configuration.title = category.name
            configuration.image = UIImage(systemName: category.icon)
            configuration.imagePlacement = .top
            configuration.imagePadding = 12
            configuration.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 8, bottom: 8, trailing: 8)
            configuration.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
                var outgoing = incoming
                outgoing.font = font
                return outgoing
            }
            configuration.baseForegroundColor = .label
            configuration.baseBackgroundColor = .systemGray6
            button.configuration = configuration
            button.tintColor = .label
            button.layer.cornerRadius = 16
            button.layer.borderWidth = 1
            button.layer.borderColor = UIColor.systemGray5.cgColor
            button.clipsToBounds = true
            button.titleLabel?.numberOfLines = 1
            button.titleLabel?.lineBreakMode = .byClipping
            button.translatesAutoresizingMaskIntoConstraints = false

            let widthConstraint = button.constraints.first { $0.identifier == "categoryButtonWidth" }
            if let widthConstraint {
                widthConstraint.constant = buttonWidth
            } else {
                let width = button.widthAnchor.constraint(equalToConstant: buttonWidth)
                width.identifier = "categoryButtonWidth"
                width.isActive = true
            }

            let heightConstraint = button.constraints.first { $0.identifier == "categoryButtonHeight" }
            if let heightConstraint {
                heightConstraint.constant = 72
            } else {
                let height = button.heightAnchor.constraint(equalToConstant: 72)
                height.identifier = "categoryButtonHeight"
                height.isActive = true
            }

            contentWidth += buttonWidth
        }

        if stackView.arrangedSubviews.count > 1 {
            contentWidth += CGFloat(stackView.arrangedSubviews.count - 1) * stackView.spacing
        }
        stackView.frame = CGRect(x: 0, y: 0, width: contentWidth, height: 76)
        scrollView.contentSize = CGSize(width: contentWidth, height: 80)
        view.bringSubviewToFront(scrollView)
        scrollView.layoutIfNeeded()
    }

    private func findScrollView(in parent: UIView) -> UIScrollView? {
        for subview in parent.subviews {
            if let scrollView = subview as? UIScrollView {
                return scrollView
            }
            if let scrollView = findScrollView(in: subview) {
                return scrollView
            }
        }
        return nil
    }

    @IBAction private func getStartButtonTapped(_ sender: UIButton) {
        guard let tabBarController else { return }
        tabBarController.selectedIndex = 1
    }

    @IBAction private func categoryButtonTapped(_ sender: UIButton) {
        guard let category = categories[sender.tag] else { return }

        guard let intro = storyboard?.instantiateViewController(withIdentifier: "CategoryTopicViewController") as? CategoryTopicViewController,
              let navigationController else { return }

        intro.topicName = category.name
        intro.title = category.name
        intro.hidesBottomBarWhenPushed = true
        navigationController.setNavigationBarHidden(true, animated: false)
        navigationController.pushViewController(intro, animated: true)

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self, weak intro, weak navigationController] in
            guard
                let self,
                let intro,
                let navigationController,
                navigationController.topViewController === intro,
                let destination = self.storyboard?.instantiateViewController(withIdentifier: "CategoryFactsViewController") as? CategoryFactsViewController
            else { return }

            destination.categoryID = sender.tag
            destination.categoryName = category.name
            destination.title = category.name

            let homeViewController = navigationController.viewControllers.first ?? self
            navigationController.setNavigationBarHidden(false, animated: true)
            navigationController.setViewControllers([homeViewController, destination], animated: true)
        }
    }
}
