Name:           ub-os-component-dkms
Version:        PACKAGE_VERSION_NEED_TO_REPLACE
Release:        1
Summary:        UB OS Component (DKMS)
License:        GPL
Requires:       dkms
Requires:       kernel-devel
Requires:       make

Source0:        ub-os-component-dkms-%{version}.tar.gz

%global debug_package %{nil}

%description
The Out-Of-Tree kernel modules of UB OS Component

%prep
%setup -q -n ub-os-component-dkms-%{version}

%build
# no need build

%install
rm -rf $RPM_BUILD_ROOT

mkdir -p $RPM_BUILD_ROOT/usr/src/ub-os-component-dkms-%{version}
cp -a . $RPM_BUILD_ROOT/usr/src/ub-os-component-dkms-%{version}/

%post
dkms add -m ub-os-component-dkms -v %{version} || true
dkms build -m ub-os-component-dkms -v %{version} || true
dkms install -m ub-os-component-dkms -v %{version} || true
depmod -a

%preun
dkms remove -m ub-os-component-dkms -v %{version} --all || true

%files
/usr/src/ub-os-component-dkms-%{version}/

%changelog
* Thu Jul 16 2026 will_niutao <niutao2@huawei.com> - 1.0-1
- init
