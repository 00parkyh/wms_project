# 📦 WMS (Warehouse Management System) - Furniture  

## 📖 프로젝트 개요  
WMS(Warehouse Management System)는 **가구(Furniture) 중심의 창고 관리 시스템**으로, 입고·출고, 재고 관리, 창고 스펙 관리, 사용자 권한 분리 등을 지원합니다.  
Java와 MySQL을 기반으로 개발되며, 관리자(Admin), 창고 관리자(Storage Manager), 사업자(Business), 운송자(Transporter), 고객센터(Customer Service) 등 다양한 역할(Role)을 고려한 **확장성 있는 구조**를 목표로 합니다.  

---

## 🎯 프로젝트 목적
- 가구 재고의 **입고/출고 프로세스 자동화**
- 창고별 **용량, 섹션 단위 관리**
- 사용자 권한 기반 접근 제어
- 효율적인 DB 설계를 통한 **SCM(Supply Chain Management) 연계**
- 협업 중심의 Git 브랜치 전략 운영  

---

## ⚙️ 기술 스택
- **Backend**: Java (JDK 17), JDBC  
- **Database**: MySQL 8.0  
- **Version Control**: Git, GitHub (Branch Protection & PR Rule 적용)  
- **Tools**: Maven, ERD(DBML), GitHub Projects  

---

## 🗂️ 데이터베이스 주요 테이블
- **Users**: 사용자 정보 및 권한(Role)  
- **Admin**: 관리자 계정  
- **Warehouse**: 창고 정보 (소/중/대 규모, 섹션 구조 포함)  
- **Item(Furniture)**: 가구 정보 (카테고리, 소재, 브랜드, 생산일자, 평점 등)  
- **Inbound / InboundLine**: 입고 처리 및 상세 내역  
- **Outbound / OutboundLine**: 출고 처리 및 상세 내역  
- **Inventory**: 재고 현황  
- **CustomerCenter**: 고객센터 문의/응답  

---

## 📑 주요 기능
- 회원가입 / 로그인 / 수정 / 탈퇴  
- 관리자(Admin) 로그인 및 회원 관리  
- 창고 등록 / 수정 / 조회  
- 가구(Furniture) 등록 및 상세 정보 관리  
- 입고(Receiving) / 출고(Shipping) 처리  
- 재고 현황 및 통계 조회  
- 고객센터 문의 처리  

---

## 🔗 Git 브랜치 전략
- `main`: 운영 브랜치 (배포용)  
- `develop`: 통합 브랜치 (테스트/머지)  
- `feature/{기능명}`: 기능 단위 개발 브랜치  
- `dev/{이니셜}`: 개인 개발 브랜치 (예: `dev/LKM`)  

### 협업 규칙
1. 각자 **개인 브랜치(dev/이니셜)** 에서 작업  
2. 기능 개발 후 **feature 브랜치**에 merge  
3. **develop 브랜치**에 PR 생성 → 코드 리뷰 후 merge  
4. 최종적으로 `main`에 반영  

---

## 📌 실행 방법
1. 저장소 클론  
   ```bash
   git clone https://github.com/00parkyh/wms_project.git
   cd wms_project
   ```

2. DB 접속 설정 파일 생성

   `util/dbinfo.example.properties`를 참고하여 `util/dbinfo.properties`를 생성합니다.

   ```properties
   driver=com.mysql.cj.jdbc.Driver
   url=jdbc:mysql://localhost:3306/wms?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Seoul&characterEncoding=UTF-8
   username=YOUR_DB_USERNAME
   userpassword=YOUR_DB_PASSWORD
   ```

   `util/dbinfo.properties`는 DB 계정 정보가 포함되므로 Git에 커밋하지 않습니다.

3. `resources/db`의 SQL 파일을 순서대로 실행하여 테이블, View, 트리거 및 프로시저를 생성합니다.

4. 필요한 경우 `resources/seed`의 Seed SQL을 실행합니다.

---

## 테스트 데이터 안내

- `resources/seed`에 포함된 이름, 계정, 비밀번호, 전화번호, 계좌번호 및 업무 데이터는 개발과 기능 검증을 위한 가상 테스트 데이터입니다.
- Seed 데이터에는 실제 개인정보나 실제 운영 계정 정보가 포함되어 있지 않습니다.
- `resources/seed/inventory_movement_demo.sql`은 입고·출고 프로시저를 호출하여 재고 이동 로그와 재고 수량 정합성을 검증하기 위한 데모 데이터입니다.
- 운영 환경에서는 Seed SQL을 실행하지 않고 별도의 보안 정책과 암호화된 계정 정보를 사용해야 합니다.

---

## 보안 주의사항

- DB 접속 정보, API Key, Token 등의 민감정보는 저장소에 커밋하지 않습니다.
- 이미 외부에 노출된 접속 정보는 파일 삭제만으로 보호되지 않으므로 해당 비밀번호 또는 인증 정보를 즉시 교체해야 합니다.
