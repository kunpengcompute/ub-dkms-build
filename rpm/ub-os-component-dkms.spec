%global debug_package %{nil}
%{!?kernelver: %define kernelver %(uname -r)}
%{!?with_devel: %define with_devel 0}

Name:           ub-os-component-dkms
Version:        PACKAGE_VERSION_NEED_TO_REPLACE
Release:        1
Summary:        UB OS Component (DKMS)
License:        GPL
Requires:       dkms
Requires:       kernel-devel
Requires:       make

Source0:        ub-os-component-dkms-%{version}.tar.gz

%description
The Out-Of-Tree kernel modules of UB OS Component

%if %{with_devel}
%package kmod-%{kernelver}
Summary:        UB OS component binary package
BuildRequires:  kernel-devel,gcc,make

%description kmod-%{kernelver}
UB OS component binary kernel modules

%package devel-%{kernelver}
Summary:        UB OS component development package
BuildRequires:  kernel-devel,gcc,make

%description devel-%{kernelver}
UB OS component development files, including header files and Module.symvers
for secondary development.
%endif

%prep
%setup -q -n ub-os-component-dkms-%{version}

%build
%if %{with_devel}
make -j`nproc` kernelver=%{kernelver}
%endif

%install
rm -rf %{buildroot}

%if %{with_devel}
#install ub-os-component-dkms-bin
mkdir -p %{buildroot}/lib/modules/%{kernelver}/updates/
find %{_builddir}%{name}-%{version} -name "*.ko" | xargs -I {} cp -a {} %{buildroot}/lib/modules/%{kernelver}/updates/

#install ub-os-component-dkms-devel
mkdir -p %{buildroot}/usr/src/%{name}-devel-%{version}
cp -a include %{buildroot}/usr/src/%{name}-devel-%{version}/
cp -a Module.symvers %{buildroot}/usr/src/%{name}-devel-%{version}/

make clean kernelver=%{kernelver}
%endif

# install ub-os-component-dkms
mkdir -p %{buildroot}/usr/src/%{name}-%{version}
cp -a . %{buildroot}/usr/src/%{name}-%{version}/

%post
dkms add -m %{name} -v %{version} || true
dkms build -m %{name} -v %{version} || true
dkms install -m %{name} -v %{version} || true

%preun
dkms remove -m %{name} -v %{version} --all || true

%files
/usr/src/%{name}-%{version}/

%if %{with_devel}
%files kmod-%{kernelver}
/lib/modules/%{kernelver}/updates/

%post kmod-%{kernelver}
depmod -a

%postun kmod-%{kernelver}
depmod -a

%files devel-%{kernelver}
/usr/src/%{name}-devel-%{version}/
%endif

%changelog
* Thu Jul 16 2026 will_niutao <niutao2@huawei.com> - 1.0-1
- init
