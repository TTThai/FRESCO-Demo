FRESCO Framework Demonstration

------

Table of Contents

1. [Overview]
2. [What the Demo Tests]
3. [Setup Instructions]
4. [Running the Demo]
5. [Understanding the Output]
6. [Technical Details]
7. [Code Walkthrough]

---

Overview

### What is FRESCO?

FRESCO (FRamework for Efficient and Secure COmputation) is a Java framework that enables Secure Multi-Party Computation (MPC) - allowing multiple parties to compute functions over their combined data without revealing individual inputs.

### What This Demo Shows

This demonstration simulates a distributed database scenario where:
- Site 1 (Alice): Holds sensitive numerical values `[1, 2, 3, 7, 8, 12, 15, 17]`
- Site 2 (Bob): Participates in computation without seeing Alice's data
- Result: Both parties learn only the final sum (65), not individual values

This is achieved through Secret Sharing - a cryptographic technique where data is split into shares distributed among parties, and computations are performed on these shares without reconstructing the original values.

### Architecture

```
┌─────────────────┐         ┌─────────────────┐
│   Site 1        │         │   Site 2        │
│   (Alice)       │◄───────►│   (Bob)         │
│                 │ Network │                 │
│  Data: [1,2,3,  │         │  No input data  │
│        7,8,12,  │         │                 │
│        15,17]   │         │                 │
└─────────────────┘         └─────────────────┘
         │                           │
         └───────────┬───────────────┘
                     │
              MPC Protocol
         (Secret Sharing)
                     │
              ┌──────▼──────┐
              │   Result: 65 │
              │  (Sum only)  │
              └──────────────┘
```

---

## What the Demo Tests

### Test Scenario

```
Party 1 (Alice): Has data [1, 2, 3, 7, 8, 12, 15, 17]
Party 2 (Bob):   Has no data

Goal: Compute sum = 65
       WITHOUT Alice revealing her individual numbers
```

### Relevant components of FRESCO

This demo showcases the following features of the FRESCO framework:

#### 1. Secret Sharing Mechanism (Core Cryptography)
   - Additive Secret Sharing: How values are split into shares
   - Share Distribution: How shares are distributed among parties
   - Share Reconstruction: How shares are recombined to reveal results
   - NOT traditional encryption (like AES/RSA) - uses secret sharing instead

#### 2. MPC Protocol Execution
   - Secure Computation Engine (SCE): Framework's execution engine
   - Protocol Builder: How computations are built and executed
   - Arithmetic Operations: Addition on secret-shared values (SInt)
   - Protocol Suite Integration: How protocol suites (dummyarithmetic/SPDZ) work

#### 3. Network Communication
   - Socket Network: TCP/IP communication between parties
   - Network Configuration: How parties discover and connect
   - Message Passing: How shares are transmitted between parties
   - Synchronization: How parties coordinate computation rounds

#### 4. Data Handling
   - Input Handling: How sensitive data enters the MPC protocol
   - Secret-Shared Data Types (SInt): How data is represented during computation
   - Output Handling: How results are revealed without exposing inputs
   - Data Flow: How data moves through the computation pipeline

#### 5. Framework Integration (End-to-End)
   - Application Building: How MPC applications are structured
   - Resource Pool Management: How cryptographic resources are managed
   - Protocol Evaluation: How protocols are evaluated and executed
   - Error Handling: How the framework handles network/computation errors

### Functional view 

1. Privacy Preservation
   - Individual data values remain secret
   - Only the final sum (65) is revealed
   - Secret sharing splits each value into shares

2. Correctness
   - Computed result (65) matches expected result (65)
   - Mathematical guarantee of secret sharing
   - Privacy doesn't compromise accuracy

3. Distributed Computation
   - Two Docker containers communicate over network
   - Demonstrates real-world distributed database scenario
   - Shows how sites can collaborate without sharing data

4. Framework Functionality
   - End-to-end integration test
   - All components (sharing, computation, reconstruction) work

### Expected Output

```
alice_1  | Expected result: 65, Result was: 65
bob_1    | Expected result: 65, Result was: 65
```

This confirms:
- Both parties computed the same result 
- Result is correct (65) 
- Individual information was not leaked

---

## Setup Instructions

### Prerequisites

- Docker Desktop installed
- At least 4GB free disk space
- Internet connection (for first-time build)
- 10-15 minutes for first-time setup

## Running the Demo

### Quick Start

1. Navigate to demo directory:
   ```powershell
   cd "fresco-master\demos\sum"
   ```

2. Run with Docker Compose:
   ```powershell
   docker-compose -f docker-compose-demo.yml up --build
   ```

3. Wait for completion (first build takes 10-15 minutes)

4. Stop the demo:
   - Press `Ctrl+C`
   - Then: `docker-compose -f docker-compose-demo.yml down`

### Using Run Scripts

Windows (PowerShell):
```powershell
.\run-demo.ps1
```

Linux/Mac:
```bash
chmod +x run-demo.sh
./run-demo.sh
```

### Protocol Suites

**Default: Dummy Arithmetic** (for demonstration)
- No real security
- Shows framework structure

**Secure: SPDZ Protocol**
- Edit `docker-compose-demo.yml`
- Replace `- dummyarithmetic` with:
  ```
  - spdz
  - -Dspdz.preprocessingStrategy=DUMMY
  ```

---

## Understanding the Output

### What you see as admin:

```
alice_1  | Expected result: 65, Result was: 65
bob_1    | Expected result: 65, Result was: 65
```
This means:

1. Both parties computed the same result, so MPC protocol worked correctly
2. Result is mathematically correct, meaning privacy didn't compromise accuracy
3. Individual values were never revealed

### What Each Party Sees

**Party 1 (Alice):**
- Her input data: `[1, 2, 3, 7, 8, 12, 15, 17]`
- Secret shares (cryptographic shares)
- Final result: 65

**Party 2 (Bob):**
- Secret shares (random numbers)
- Final result: 65
- Does NOT see Alice's original input values

---

## Technical Details

Secret Sharing mechanism

1. Sharing Phase: A secret value `x` is split into shares `x₁, x₂`
   - Party 1 holds `x₁`
   - Party 2 holds `x₂`
   - `x = x₁ + x₂ (mod p)` where `p` is a large prime
   - Individual shares reveal nothing about `x`

2. Computation Phase: Operations performed on shares
   - Addition: `(x₁ + y₁, x₂ + y₂)` = shares of `(x + y)`
   - Each party computes locally on their shares
   - No party sees actual values

3. Reconstruction Phase: Only final result revealed
   - Parties exchange shares of the result
   - Original value reconstructed: `result = share₁ + share₂`
   - Individual inputs remain secret

### Step-by-Step Process

```
1. INPUT 
   Alice has data: [1, 2, 3, 7, 8, 12, 15, 17]
   For each value v:
     - Alice generates random share r
     - Alice sends (v - r) to Bob
     - Alice keeps r
     - Bob receives (v - r)
   Result: Shares distributed, no party sees full value

2. COMPUTATION 
   To compute SUM:
     - Alice: sum₁ = r₁ + r₂ + ... + r₈
     - Bob:   sum₂ = (v₁-r₁) + (v₂-r₂) + ... + (v₈-r₈)
   Operations performed on shares locally
   No communication of actual values

3. RECONSTRUCTION 
   Alice sends sum₁ to Bob
   Bob computes: result = sum₁ + sum₂ = 65
   Both parties learn the result
   Individual inputs remain secret
```

### Privacy Guarantees

What is Protected:
- Individual data values (never revealed)
- Intermediate computation steps (hidden)
- Communication content (only encrypted shares transmitted)

What is Revealed (by design):
- Final aggregate result (65) - necessary for utility
- Number of inputs (8 values) - metadata
- Communication patterns (but not content)

### Network Communication

- Parties communicate over TCP/IP (port 8080)
- Only secret-shared values (shares) are transmitted
- No plaintext data is ever sent over the network
- Note: With dummyarithmetic protocol, shares are sent in the clear (for demonstration). With SPDZ protocol, shares are encrypted.

### What This Demo Does NOT Test

- ❌ **Traditional Encryption** (AES, RSA, etc.) - Uses secret sharing instead
- ❌ **Database Operations** - Simulates database scenario but doesn't test actual DB queries
- ❌ **Authentication/Authorization** - No access control mechanisms
- ❌ **Data Storage** - Only tests computation, not persistence
- ❌ **Malicious Security** - Only tests honest-but-curious model (semi-honest)
- ❌ **Performance Under Load** - Small-scale demonstration only

---

# Giải thích code

### Cơ chế Secret sharing
nằm ở `core/src/main/java/dk/alexandra/fresco/framework/util/ArithmeticDummyDataSupplier.java`
Additive Secret Sharing
```java
class DummyBigIntegerSharer implements SecretSharer<BigInteger> {
    /**
     * Tạo giá trị secret share tùy vào input
     * Cho mỗi x, sẽ có các share: x₁, x₂ đảm bảo x = x₁ + x₂ (mod p)
     */
    @Override
    public List<BigInteger> share(BigInteger input, int numShares) {
        // Tạo random share (numShares - 1)
        List<BigInteger> shares = getNextRandomElements(numShares - 1);
        BigInteger sumShares = MathUtils.sum(shares, modulus);
        // Share cuối = input - tổng của các share trước
        BigInteger diff = reducer.apply(input.subtract(sumShares));
        shares.add(diff);
        return shares;  // Trả về arr [x₁, x₂, ..., xₙ] với x = sum(share)
    }

    /**
     * Cộng lại secret share vào kết quả tính toán đúng
     */
    @Override
    public BigInteger recombine(List<BigInteger> shares) {
        return MathUtils.sum(shares, modulus);  // x = x₁ + x₂ + ... + xₙ
    }
}
```

**Nội dung demo:** `demos/sum/src/main/java/dk/alexandra/fresco/demo/InputApplication.java`
```java
// Line 42: Bên 1 cho giá trị thực và chạy secret share
result.add(numeric.input(BigInteger.valueOf(this.inputs[i]), 1));

// Line 44: Bên 2 cho null (trong trường hợp này bên 2 không ra giá trị) - nhận share mà không biết bên 1 giá trị thực là gì
result.add(numeric.input(null, 1));
```

### Cơ chế của giao thức MPC 
`core/src/main/java/dk/alexandra/fresco/framework/sce/SecureComputationEngineImpl.java`

**Phần engine tính toán**
```java
private <OutputT> DRes<OutputT> evalApplication(
    Application<OutputT, BuilderT> application,
    ResourcePoolT resourcePool, Network network) {
    
    // Khởi tạo nhóm giao thức
    BuilderFactory<BuilderT> protocolFactory = 
        this.protocolSuite.init(resourcePool);
    BuilderT builder = protocolFactory.createSequential();
    
    // Build phần tính toán computation trong mục application
    final DRes<OutputT> output = application.buildComputation(builder);
    
    // Đánh giá giao thức
    EvaluationStatistics eval = this.evaluator.eval(
        builder.build(), resourcePool, network);
    
    return output;
}
```

**Sử dụng demo trong này:** `demos/sum/src/main/java/dk/alexandra/fresco/demo/InputSumExample.java`
```java
// Line 40: Chạy tính toán MPC
BigInteger result = sce.runApplication(app, resourcePool, network);
```

**Phép toán trên SecretShare**
```java
// demos/sum/src/main/java/dk/alexandra/fresco/demo/SumAndOutputApplication.java
// 28-34: Phép toán cộng trên giá trị của Secret Share (SInt)
for (SInt input : inputs) {
    if (sum == null) {
        sum = input;
    } else {
        // Cộng trên giá trị share chứ ko phải plaintext nên dùng phần này
        sum = seq.numeric().add(sum, input);
    }
}
// Line 35: Lên giá trị cuối
return seq.numeric().open(sum);
```

### Giao tiếp network
'core/src/main/java/dk/alexandra/fresco/framework/network/socket/SocketNetwork.java`

**TCP/IP socket**
```java
public class SocketNetwork implements CloseableNetwork {
    private final Map<Integer, Sender> senders;
    private final Map<Integer, Receiver> receivers;
    
    @Override
    public void send(int partyId, byte[] data) {
        if (partyId == conf.getMyId()) {
            this.selfQueue.add(data);  // Bên local
        } else {
            // Gửi sang bên trực tuyến trên socket TCP
            this.senders.get(partyId).queueMessage(data);
        }
    }
    
    @Override
    public byte[] receive(final int partyId) {
        if (partyId == conf.getMyId()) {
            return selfQueue.take();  // Bên local và trực tuyến như ở trên
        }
        return receivers.get(partyId).pollMessage(RECEIVE_TIMEOUT);
    }
}
```

**Config của network**
```java
demos/common/src/main/java/dk/alexandra/fresco/demo/cli/CmdLineUtil.java
// 165-200: Parse thoont tin từng bên và tạo network
private void parseAndSetupNetwork() throws ParseException {
    int myId = parseNonzeroInt("i");
    final Map<Integer, Party> parties = new HashMap<>();
    
    // Parse format: "1:alice:8080"
    for (String partyOptions : this.cmd.getOptionValues("p")) {
        String[] p = partyOptions.split(":");
        int id = Integer.parseInt(p[0]);
        InetAddress.getByName(p[1]);  // Kiểm chứng hostname
        int port = Integer.parseInt(p[2]);
        Party party = new Party(id, p[1], port);
        parties.put(id, party);
    }
    
    // Tạo config
    this.networkConfiguration = new NetworkConfigurationImpl(myId, parties);
    this.network = () -> new SocketNetwork(networkConfiguration);
}
```

### Data Handling

**Input Handling dạng secret share**
```java
demos/sum/src/main/java/dk/alexandra/fresco/demo/InputApplication.java
@Override
public DRes<List<SInt>> buildComputation(ProtocolBuilderNumeric producer) {
    return producer.par(par -> {
        Numeric numeric = par.numeric();
        List<DRes<SInt>> result = new ArrayList<>(length);
        for (int i = 0; i < this.length; i++) {
            if (this.inputs != null) {
                // Bên 1, giá trị thực chuyển thành ss
                result.add(numeric.input(BigInteger.valueOf(this.inputs[i]), 1));
            } else {
                // Bên 2, gửi null, nhận giá trị share
                result.add(numeric.input(null, 1));
            }
        }
        return () -> result.stream().map(DRes::out).collect(Collectors.toList());
    });
}
```

**Output Handling Tái tạo sau share**
```java
demos/sum/src/main/java/dk/alexandra/fresco/demo/SumAndOutputApplication.java
// Line 35: trả về
return seq.numeric().open(sum); 
```

** Data type của Secret-Share (SInt)**
```java
// SInt = Secret Integer (secret-share integer)
// Operation dùng đc với SInt, nhma ko với int thường
DRes<SInt> sum = seq.numeric().add(sum, input);  // Phép cộng
DRes<BigInteger> result = seq.numeric().open(sum);  // Reconstruct thành BigInteger
```

### Tích hợp Framework 

**Code: Application Structure**
```java
// Location: demos/sum/src/main/java/dk/alexandra/fresco/demo/InputSumExample.java
// Lines 24-46: Complete application flow
public <ResourcePoolT extends ResourcePool> void runApplication(
    SecureComputationEngine<ResourcePoolT, ProtocolBuilderNumeric> sce,
    ResourcePoolT resourcePool, Network network) {
    
    // 1. Determine party role
    int myId = resourcePool.getMyId();
    
    // 2. Create input application based on party
    InputApplication inputApp;
    if (myId == 1) {
        inputApp = new InputApplication(inputs);  // Party 1 has data
    } else {
        inputApp = new InputApplication(inputs.length);  // Party 2 has no data
    }
    
    // 3. Create computation application
    SumAndOutputApplication app = new SumAndOutputApplication(inputApp);
    
    // 4. Execute via Secure Computation Engine
    BigInteger result = sce.runApplication(app, resourcePool, network);
    
    // 5. Verify correctness
    System.out.println("Expected result: " + sum + ", Result was: " + result);
}
```

**Code: Resource Pool Management**
```java
// Location: demos/sum/src/main/java/dk/alexandra/fresco/demo/InputSumExample.java
// Lines 53-68: Framework initialization
public static <ResourcePoolT extends ResourcePool> void main(String[] args) 
    throws IOException {
    
    // Parse arg trong command line 
    CmdLineUtil<ResourcePoolT, ProtocolBuilderNumeric> util = new CmdLineUtil<>();
    util.parse(args);
    
    // Lấy protocol suite
    ProtocolSuite<ResourcePoolT, ProtocolBuilderNumeric> psConf = 
        util.getProtocolSuite();
    
    // Tạo engine cho tính toán (Secure Computation)
    SecureComputationEngine<ResourcePoolT, ProtocolBuilderNumeric> sce =
        new SecureComputationEngineImpl<>(psConf, util.getEvaluator());
    
    // Lấy dữ liệu (phần này quản lý nội dung mã hóa)
    ResourcePoolT resourcePool = util.getResourcePool();
    
    // Call network
    Network network = util.getNetwork();
    
    // Chạy app và cleanup
    new InputSumExample().runApplication(sce, resourcePool, network);
    util.closeNetwork();
    sce.close();
}
```

---
## Mục sau là note lại nội dung chính để viết lại phần báo cáo
## Functional View

### 1. Bảo mật quyền riêng tư
```java
// InputApplication.java, Line 44
// Bên 2 khai báo null và không biết giá trị thật
// Trên thực tế thì bên 2 sẽ giống như bên kiểm tra pháp lý của EU hay các bên cần truy vấn thông tin nâng cao của khách hàng như là rủi ro tín dụng
// Bên 1 sẽ là các ngân hàng liên thông.
result.add(numeric.input(null, 1));
```
// Followup: chỉ kết quả cuối đc trả về cho bên 2:
```java
// SumAndOutputApplication.java, Line 35
// như nói ở trên, ở đây chỉ trả về open() cho sum của ss đã tính
return seq.numeric().open(sum); 
```

### 2. Độ chính xác

**Evidence:** Result verification
```java
// InputSumExample.java, Lines 41-45
// Phần này chủ yếu chứng minh phần toán trong computation engine chạy đúng, còn này để kiểm định lại.
int sum = 0;
for (int i : inputs) {
    sum += i;  // expected sum
}
System.out.println("Expected result: " + sum + ", Result was: " + result);
```

### 3. Tính toán theo dạng phân tán (Distributed Computation)

Giao tiếp theo network
```java
// SocketNetwork.java cho mỗi bên có 1 socket TCP/IP, gồm 1 sender và 1 rêciver
private final Map<Integer, Sender> senders;    // 1 sender 
private final Map<Integer, Receiver> receivers; // 1 receiver 

// Gửi tin nhắn qua network, nhưng mà nội dung tin nhắn không trả về, nếu muốn có thì mở thêm 1 open()
this.senders.get(partyId).queueMessage(data);
```

Tính toán đa bên
```java
// CmdLineUtil.java Config cho từng bên
// Format: "1:alice:8080", "2:bob:8080"
Party party = new Party(id, hostname, port);
parties.put(id, party);
```

### 4. Func của framework

End-to-end
```java
// SecureComputationEngineImpl.java có đủ pipeline exc 
BuilderT builder = protocolFactory.createSequential();
DRes<OutputT> output = application.buildComputation(builder);
EvaluationStatistics eval = this.evaluator.eval(builder.build(), resourcePool, network);
return output;  
```

Tích hợp Protocol suite cho nếu muốn đổi sang giao thức spdz
```java
// InputSumExample.java là phần abstraction
ProtocolSuite<ResourcePoolT, ProtocolBuilderNumeric> psConf = util.getProtocolSuite();
SecureComputationEngine<ResourcePoolT, ProtocolBuilderNumeric> sce =
    new SecureComputationEngineImpl<>(psConf, util.getEvaluator());
// Dùng cho dummyarithmetic với spdz và thêm các giao thức ngoài vào đây
```

---

### Code Structure - Nội dung từ markdown gốc.

```
demos/sum/
├── src/main/java/dk/alexandra/fresco/demo/
│   ├── InputSumExample.java      # Main entry point
│   ├── InputApplication.java      # Handles secret sharing
│   └── SumAndOutputApplication.java # Computes sum
├── src/test/java/...
│   └── TestInputSumExample.java   # Unit tests
└── docker-compose.yml             # Container orchestration
```

### Key Files

**1. InputSumExample.java** - Main Entry Point
```java
// Line 30: Test data
int[] inputs = new int[]{1, 2, 3, 7, 8, 12, 15, 17};

// Lines 31-37: Party 1 inputs data, Party 2 doesn't
if (myId == 1) {
    inputApp = new InputApplication(inputs);  // Alice has data
} else {
    inputApp = new InputApplication(inputs.length);  // Bob has no data
}

// Line 40: Run MPC computation
BigInteger result = sce.runApplication(app, resourcePool, network);

// Lines 41-45: Verify correctness
System.out.println("Expected result: " + sum + ", Result was: " + result);
```

**2. InputApplication.java** - Secret Sharing
```java
// Lines 41-45: Secret sharing happens here
if (this.inputs != null) {
    // Party 1: Provides actual value
    result.add(numeric.input(BigInteger.valueOf(this.inputs[i]), 1));
} else {
    // Party 2: Provides null (doesn't know the value)
    result.add(numeric.input(null, 1));
}
```

**3. SumAndOutputApplication.java** - Computation
```java
// Lines 28-34: Add all secret-shared values
for (SInt input : inputs) {
    if (sum == null) {
        sum = input;
    } else {
        // Addition happens on SHARES, not plaintext!
        sum = seq.numeric().add(sum, input);
    }
}

// Line 35: Reveal only the final result
return seq.numeric().open(sum);
```

### Data Flow

```
1. STARTUP
   ├─ InputSumExample.main() called
   ├─ CmdLineUtil parses arguments
   ├─ Network connections established
   └─ Protocol suite initialized

2. INPUT PHASE
   ├─ Party 1: Has data [1,2,3,7,8,12,15,17]
   ├─ Party 2: Has no data
   ├─ InputApplication creates secret shares
   └─ Result: List of secret-shared integers (SInt)

3. COMPUTATION PHASE
   ├─ SumAndOutputApplication receives secret shares
   ├─ Operations happen locally on shares
   └─ No communication of actual values

4. RECONSTRUCTION PHASE
   ├─ Parties exchange final shares
   ├─ Result = sum₁ + sum₂ = 65
   └─ Both parties learn the result

5. VERIFICATION
   └─ Compare result (65) with expected (65)
```

### Note for testing

Change Input Data:
Edit `InputSumExample.java` line 30:
```java
int[] inputs = new int[]{10, 20, 30, 40, 50};
```

Add Logging:
```java
System.out.println("=== Party " + myId + " ===");
if (myId == 1) {
    System.out.println("My input data: " + Arrays.toString(inputs));
} else {
    System.out.println("I have no input data");
}
```

---





