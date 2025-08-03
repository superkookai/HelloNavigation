//
//  SimpleDoctorRoute.swift
//  HelloNavigation
//
//  Created by Weerawut Chaiyasomboon on 03/08/2568.
//

import SwiftUI

enum SimpleDoctorRoutes: Hashable {
    case list([Doctor])
    case create
    case detail(Doctor)
    
    @ViewBuilder
    var destination: some View {
        switch self {
        case .list(let doctors):
            SimpleDoctorListScreen(doctors: doctors)
        case .create:
            Text("Create Doctor")
        case .detail(let doctor):
            Text("Detail of Doctor: \(doctor.name)")
        }
    }
}

struct SimpleDoctorListScreen: View {
    @Environment(SimpleDoctorRouter.self) var router
    
    let doctors: [Doctor]
    
    var body: some View {
        List {
            ForEach(doctors) { doctor in
                Text(doctor.name)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        router.push(.detail(doctor))
                    }
            }
        }
    }
}

@Observable
class SimpleDoctorRouter {
    var routes: [SimpleDoctorRoutes] = []
    
    func push(_ route: SimpleDoctorRoutes) {
        routes.append(route)
    }
}


struct SimpleDoctorRoute: View {
    @Environment(SimpleDoctorRouter.self) var router
    
    @State private var doctors: [Doctor] = [.init(name: "Jane"),.init(name: "Joe"),.init(name: "John")]
    
    var body: some View {
        @Bindable var router = router
        
        NavigationStack(path: $router.routes) {
            VStack {
                Button("Go to Doctor List") {
                    router.push(.list(doctors))
                }
                
                Button("Go to Create Doctor") {
                    router.push(.create)
                }
            }
            .navigationDestination(for: SimpleDoctorRoutes.self) { route in
                route.destination
            }
        }
    }
}

#Preview {
    SimpleDoctorRoute()
        .environment(SimpleDoctorRouter())
}
