module forces
    use constants
    implicit none
contains

    subroutine accelerations(mass, pos, acc)
        real(dp), intent(in)  :: mass(:), pos(:,:)
        real(dp), intent(out) :: acc(:,:)
        real(dp) :: d(3), r
        integer :: i, j

        acc = 0.0_dp
        do i = 1, size(mass) - 1
        do j = i + 1, size(mass)
            d = pos(:,j) - pos(:,i)
            r = norm2(d)
            if (r < tiny(r)) then
            print *, 'Error: objects', i, 'and', j, 'are at the same position'
            stop 1
            end if
            acc(:,i) = acc(:,i) + G * mass(j) * d / r**3
            acc(:,j) = acc(:,j) - G * mass(i) * d / r**3
        end do
        end do
    end subroutine accelerations

    subroutine total_energy(mass, pos, vel, energy)
        real(dp), intent(in) :: mass(:), pos(:,:), vel(:,:)
        real(dp), intent(out) :: energy
        integer :: i, j

        energy = 0.0_dp
        do i = 1, size(mass)
        energy = energy + 0.5_dp * mass(i) * sum(vel(:,i)**2)
        do j = i + 1, size(mass)
            energy = energy - G * mass(i) * mass(j) / norm2(pos(:,j) - pos(:,i))
        end do
        end do
    end subroutine total_energy
end module forces
