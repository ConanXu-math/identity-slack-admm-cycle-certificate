from argparse import ArgumentParser
from dataclasses import dataclass
from fractions import Fraction

from sympy import Expr, Matrix, MatrixBase, QQ, Rational, cancel, eye, simplify, sqrt, symbols, zeros
from sympy.polys.matrices import DomainMatrix


I2 = eye(2)
I3 = eye(3)
E = Matrix([[0, 0], [1, 0], [0, 1]])
J = Matrix([[0, -1], [1, 0]])
B = Matrix([1, 0, 0])
ELL = Matrix([0, -1, -1])


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def zero(expr, label):
    if isinstance(expr, MatrixBase):
        for i, entry in enumerate(expr):
            zero(entry, f"{label}, entry {i}")
        return
    require(cancel(expr) == 0, label)


def skew(mat):
    return mat[0, 1] - mat[1, 0]


@dataclass(frozen=True)
class Plane:
    c: Expr
    s: Expr
    U: Matrix
    T: Matrix
    M: Matrix
    N: Matrix
    Cx: Matrix
    Cy: Matrix


def coefficients(t, r, m=2, n=8):
    s, c = 2*r/(1+r**2), (1-r**2)/(1+r**2)
    U, T = c*I2 + s*J, J - r*I2
    M = Matrix([[m, 0], [n, m]])
    N = 7*T - M
    return Plane(c, s, U, T, M, N, 7*t*U-s*M-s*N*U, 7*t*U-s*(M+N))


def columns(f, a, d):
    u, v = Matrix([a, 0]), Matrix([-a/2, -d])
    X = u.T.col_join(f.s*f.M)
    Y = v.T.col_join(f.s*f.N)
    Z = (-(u+v).T).col_join(zeros(2))
    Dx = (f.s*u.T*f.T).col_join(f.Cx)
    Dy = (f.s*(u+v).T*f.T).col_join(f.Cy)
    Hx = u*u.T*f.T + f.M.T*f.Cx
    Hy = v*(u+v).T*f.T + f.N.T*f.Cy
    return X, Y, Z, Dx, Dy, Hx, Hy


def verify_symbolic():
    # 将正文中的更新式与附录给出的矩阵逐项比较。
    r, t, a, d, m, n = symbols("r t a d m n", real=True)
    f = coefficients(t, r, m, n)
    U = f.U
    X, Y, Z, Dx, Dy, Hx, Hy = columns(f, a, d)
    zero(U.T*U-I2, "orthogonality")
    zero(U-I2-f.s*f.T, "inverse rotation")
    zero(X+Y+Z-7*E*(U-I2), "multiplier")
    zero(Dx-7*t*E*U+X+(Y+Z)*U, "x stationarity")
    zero(Dy-7*t*E*U+X+Y+Z*U, "y stationarity")
    zero(7*t*E*U-X-Y-Z-E*f.Cy, "projection input")
    zero(X.T*Dx-f.s*Hx, "x normalization")
    zero(Y.T*Dy-f.s*Hy, "y normalization")
    A = skew(f.M.T*f.Cx)
    B0 = skew(f.N.T*f.Cy)
    zero(skew(Hx)-A+a**2, "x symmetry equation")
    zero(skew(Hy)-B0-a**2/4+a*d*r+d**2, "y symmetry equation")
    zero(A.subs(r, 0)-7*n*t, "first radicand at zero")
    zero(B0.subs(r, 0)-7*(14-n)*t, "second coefficient at zero")
    base = {n: 8, r: 0, a: sqrt(56*t), d: sqrt(56*t)}
    zero(Hx.subs(base)-7*t*m*I2, "first limiting matrix")
    zero(Hy.subs(base)-7*t*Matrix([[4-m, 1], [1, 4-m]]), "second limiting matrix")
    zero((X+Y+Z).T*(X+Y+Z)-98*(1-f.c)*I2, "squared residual")
    print("Symbolic identities verified for the rotation, sweep, limiting matrices and residual.")


def extend(W, D):
    # 插值时使用未归一化的矩阵，避免遗漏正弦因子。
    H = W.transpose()*D
    require(H == H.transpose(), "interpolation matrix symmetry")
    C = H.inv()*D.transpose()
    V = DomainMatrix.eye(3, W.domain).to_dense()-W*C
    K = D*C+V.transpose()*V
    require((C*W-DomainMatrix.eye(2, W.domain)).is_zero_matrix, "left inverse")
    require((K*W-D).is_zero_matrix, "interpolation")
    require(K == K.transpose(), "Hessian symmetry")
    for j in (1, 2, 3):
        minor = K.domain.to_sympy(K[:j, :j].det())
        require(minor.is_positive, f"Hessian minor {j}")
    return K


def select(t):
    r = Rational(1, 20)
    # 严格不等式在零点附近成立。给定步长后逐次减半。
    while True:
        f = coefficients(t, r)
        A = skew(f.M.T*f.Cx)
        disc = skew(f.N.T*f.Cy) + A*(1+r**2)/4
        if A > 0 and disc > 0:
            a, d = sqrt(A), sqrt(disc) - r*sqrt(A)/2
            data = columns(f, a, d)
            Hx, Hy = data[-2:]
            for H in (Hx, Hy):
                zero(H-H.T, "Gram symmetry")
            minors = [cancel(v) for H in (Hx, Hy) for v in (H[0, 0], H.det())]
            require(all(v.is_positive is not None for v in minors), "undecided sign")
            if all(v.is_positive for v in minors):
                return r, f, a, d, data
        r /= 2


def verify_instance(t, show_data):
    r, f, a, d, data = select(t)
    X, Y, Z, Dx, Dy, Hx, Hy = data
    # 在两个根式生成的代数数域中检验等式，避免依赖根式的书写形式。
    field = QQ.algebraic_field(a, d)

    def exact(matrix):
        return DomainMatrix.from_Matrix(matrix, fmt="dense").convert_to(field)

    W, V = exact(X), exact(Y)
    P, Q = extend(W, exact(Dx)), extend(V, exact(Dy))
    R = f.U.T
    # 直接以旧相位为变量核对原问题中的两次线性求解及投影输入。
    x_gap = (P+exact(I3))*W*exact(R) + exact(Y+Z-7*t*E)
    y_gap = (Q+exact(I3))*V*exact(R) + exact(X*R+Z-7*t*E)
    require(x_gap.is_zero_matrix, "original x solve")
    require(y_gap.is_zero_matrix, "original y solve")
    zero(7*t*E-(X+Y)*R-(Z+E*f.Cy)*R, "original projection input")
    zero(7*t*E*(R-I2)+t*(X+Y+Z)*R, "original multiplier update")
    zero(Z[1:, :], "fixed zero slacks")
    require(0 < f.c < 1 and f.s > 0, "nontrivial rotation")
    eps = Rational(1, 100)
    # 对每个投影分量使用 Cauchy–Schwarz 不等式，覆盖整圆。
    slopes = [cancel(row.dot(row)) for row in (Z.row(0), f.Cy.row(0), f.Cy.row(1))]
    while not all((1-eps**2*v).is_positive for v in slopes):
        require(all((1-eps**2*v).is_positive is not None for v in slopes), "undecided margin")
        eps /= 2
    p0 = Matrix([eps, 0])
    y0, z0, lam0 = Y*p0, B+Z*p0, ELL+7*t*E*p0
    x0 = B-y0-z0
    zero(x0+y0+z0-B, "feasible initialization")
    require(z0[0].is_positive and z0[1] == z0[2] == 0, "nonnegative slack")
    residual = (X+Y+Z)*R
    zero(residual.T*residual-98*(1-f.c)*I2, "constant residual on the plane")
    norm2 = 98*(1-f.c)*eps**2
    require(norm2 > 0, "positive squared residual")
    require((2*f.c).q != 1, "nonintegral rational trace")
    if t == 1:
        require(r == Rational(1, 20) and eps == Rational(1, 100), "standard example")
        zero(a**2-Rational(8974552, 160801), "standard value of a")
        zero((d+a/40)**2-Rational(4490219, 80200), "standard value of d")
        zero(Hx-Matrix([[9269752, 36800], [36800, 11238190]])/804005, "printed Hx")
        off = a**2/4-a*d/40-7
        zero(Hy-Matrix([[a**2/80+a*d/2-Rational(329, 20), off],
                        [off, a*d/2-d**2/20-Rational(329, 20)]]), "printed Hy")
        require(Rational(74, 10) < a < Rational(75, 10), "bound on a")
        require(Rational(72, 10) < d < Rational(74, 10), "bound on d")
        zero(f.Cy-7*I2, "standard projection bound")
        require(slopes[0] < 12**2, "standard slack bound")
        zero(norm2-Rational(49, 2500*401), "standard residual")
    print(f"Exact instance verified for theta={t}, r={r}, epsilon={eps}.")
    print(f"Squared residual after every sweep = {norm2}. Rotation trace = {2*f.c}.")
    if show_data:
        for name, matrix in (("P", P.to_Matrix()), ("Q", Q.to_Matrix()), ("x0", x0), ("y0", y0),
                             ("z0", z0), ("lambda0", lam0), ("R", R)):
            print(f"{name} = {matrix.applyfunc(simplify)}")


def main():
    parser = ArgumentParser(description="Verify the fixed-branch ADMM construction in exact arithmetic.")
    parser.add_argument("--step", type=Fraction, default=Fraction(1),
                        help="positive rational multiplier step with beta=1 (default 1)")
    parser.add_argument("--show-data", action="store_true", help="print the Hessians and start")
    args = parser.parse_args()
    if args.step <= 0:
        parser.error("--step must be positive")
    verify_symbolic()
    verify_instance(Rational(args.step.numerator, args.step.denominator), args.show_data)


if __name__ == "__main__":
    main()
